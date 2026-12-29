local StringParseLib = require('scripts.TaoinsScriptingResources.Require.StringParseFunctions')






local function GrabNodeIDs(Passed)

    local NodeIDs = {}
    for k,v in pairs(Passed) do
        if v["Node"]then
             
            -- grab the table that has the node function
            local reqTable = require(v["ScriptPath"])

            -- pass the node function the string "Node"
            -- node functions will read this and return said their NodeIDs
            local NodeID = reqTable[v["FunctionName"]]("Node")

            -- store the NodeID as a key for an empty table
            -- this table will be filled with the nested functions later
            NodeIDs[NodeID]={}
        end

    end

    -- pass the nodes back
    return NodeIDs
end



local function ParseStringIntoInstructionTable(PassedString)
    -- break up the data in the string into the data labels and data values
    local listOfDataStrips = StringParseLib.GrabListFromString(PassedString,"[^#]+","#")


    local instructionTable = {}
    for k,v in pairs(listOfDataStrips) do
        -- seperate the Labels and the data and place them in the table as key and value
        instructionTable[string.gsub(v,":[^:]+","")] = string.gsub(v,"[^:]+:","")
    end

    -- pass the table back
    return instructionTable
end



--========================================================================================================================================================================================================
-- Filter down to the current build script and parse its data
--========================================================================================================================================================================================================
local function filterPassedTableToUsedScriptType(scriptType,Passed)
    local AssemblyInstructions = {}
    
    for k,v in pairs(Passed) do

        -- checks if the table value is the instruction set we're looking for
        if(string.find(k,"#"..scriptType.."#"))then 

            -- go to the file path and read each line to a string
            for k2 in v:gmatch("[^\n]+") do
        
                -- send the string to get parsed into a table
                AssemblyInstructions[k2] = ParseStringIntoInstructionTable(k2)

            end

        end

    end

    return AssemblyInstructions
end





--========================================================================================================================================================================================================
--This function builds a table of functions that will be iterated through by the CallOrParse function.
--The table basically acts as a dynamically built script
--========================================================================================================================================================================================================
function RequireBuilderFunc(scriptType,Passed)

    -- filter down to just the build script and parse its data into a table
    local AssemblyInstructions = filterPassedTableToUsedScriptType(scriptType,Passed)


    -- introduce the table where the functions will be stored and ran from
    local FuncTable = {}

    -- grab the node ids from the assembly instructions, this is for injectable functions
    local Nests = GrabNodeIDs(AssemblyInstructions)


    for k,v in pairs(AssemblyInstructions) do

        -- if the current instruction is for a top level function, we add it to the FuncTable
        if not v["Nest"] then
            
        
            -- we get the table that has the function, 
            local reqTable = require(v["ScriptPath"])

            -- pull the function we want, 
            -- and add it to the table
            FuncTable[tonumber(v["IndexPosition"])] = reqTable[v["FunctionName"]]
        end

        -- if the current instruction is for a nested function, we add it to the Nests table
        if v["Nest"] then
            -- we get the table that has the function, 
            local reqTable = require(v["ScriptPath"])

           Nests[v["Nest"]][tonumber(v["IndexPosition"])] = reqTable[v["FunctionName"]]


        end

    end

    -- add the Nest tables to a non-numeic key in the FuncTable
    -- this makes sure only the functions access the Nests tables
    for k, v in pairs(Nests) do
        FuncTable[k] = v
    end


    -- pass that table of functions back when we're done
    return FuncTable
end








--========================================================================================================================================================================================================
--This runs the function table after it's been assembled
--========================================================================================================================================================================================================
function CallOrParse(FuncTableObject,passedTable,funcTablePassed)
    
    --if the current FuncTableObject is a function, run it
    if type(FuncTableObject) == "function" then
        passedTable = FuncTableObject(passedTable,funcTablePassed)
    end

    --if the current FuncTableObject is a table, recurse and run
    if type(FuncTableObject) == "table" then
        
        -- we use ipairs so we don't grab the NestTables
        -- we only want what's in the numeric keys
        for k, v in ipairs(FuncTableObject) do
            
            -- here's where the recursion happens
            passedTable=CallOrParse(v,passedTable,funcTablePassed)

        end

    end

    return passedTable
end







return {RequireBuilder=RequireBuilderFunc,
        CallOrParse=CallOrParse
    }