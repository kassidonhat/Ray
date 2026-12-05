local StringParseLib = require('scripts.Require.StringParseFunctions')
local vfs = require('openmw.vfs')





local function grabTableFromFile(stringPassed)
    -- get the path to the file where the function is stored
    local FunctionLoc = StringParseLib.GrabDataFromString(stringPassed,"ScriptPath:[.%w]+#","ScriptPath:","#")

    -- we require the script at the path we just found and return    
    return require(FunctionLoc)
end




local function GrabNodeIDs(Passed)

    local NodeIDs = {}
    for k,v in pairs(Passed) do
        if v["Node"]then
             
            -- local reqTable = grabTableFromFile(k)
            local reqTable = require(v["ScriptPath"])

            -- pass the function the string "DependencyInjection"
            -- the functions that have injectables will read this and return said injectables
            local NodeID = reqTable[v["FunctionName"]]("Node")

            -- store the injectable with it's name
            NodeIDs[NodeID]={}
        end

    end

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

    return instructionTable
end



--========================================================================================================================================================================================================

--========================================================================================================================================================================================================
local function filterPassedTableToUsedScriptType(scriptType,Passed)
    local AssemblyInstructions = {}
    
    for k,v in pairs(Passed) do

        -- checks if the table value is the instruction set we're looking for
        if(string.find(k,"#"..scriptType.."#"))then 

            -- go to the file path and read each line to a string
            for k2,v2 in vfs.lines(v) do
        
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

    local AssemblyInstructions = filterPassedTableToUsedScriptType(scriptType,Passed)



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
        
        for k, v in ipairs(FuncTableObject) do
            
            -- here's where the recursion happens
            passedTable=CallOrParse(v,passedTable,funcTablePassed)

        end

    end

    return passedTable
end








-- --========================================================================================================================================================================================================
-- --This Builds the program and runs it
-- --it's here to see if I can invoke inside of a function
-- --========================================================================================================================================================================================================
-- function BuildAndRun(passedTable)

--     local FuncTable = RequireBuilderFunc(passedTable.EventScript,passedTable)
--     passedTable["EventScript"] = nil

    
--     CallOrParse(FuncTable,passedTable)
-- end


return {RequireBuilder=RequireBuilderFunc,
        CallOrParse=CallOrParse
    }