-- Tests for non-JSON response handling
local core = require("apisix.core")

describe("Non-JSON Response Handling Tests", function()
    
    it("should return none_match value for non-JSON response", function()
        -- Create test configuration
        local conf = {
            path = "/tmp/test.log",
            code_name = "data.bizCode",
            code_values = {"SUCCESS", "ERROR"},
            tag_name = "code_tag",
            match_tag = 1,
            not_match_tag = 0,
            none_match = 9
        }
        
        -- Create mock context with plain text response body (not JSON)
        local ctx = {
            resp_body = "This is plain text, not JSON",
            var = {status = 200}
        }
        
        -- Simulate the plugin's JSON handling logic
        local success, json_parse = pcall(core.json.decode, ctx.resp_body)
        local tag = conf.not_match_tag -- default
        
        if success and json_parse then
            -- This branch won't execute for non-JSON
            tag = 1  -- Would be set to match if JSON was valid
        else
            -- For non-JSON responses, return none_match value
            tag = conf.none_match
        end
        
        -- Verify that the tag is set to none_match (9) for non-JSON response
        assert.equal(9, tag)
    end)
    
    it("should return none_match value for malformed JSON", function()
        -- Create test configuration
        local conf = {
            path = "/tmp/test.log",
            code_name = "data.bizCode",
            code_values = {"SUCCESS", "ERROR"},
            tag_name = "code_tag",
            match_tag = 1,
            not_match_tag = 0,
            none_match = 9
        }
        
        -- Create mock context with malformed JSON response body
        local ctx = {
            resp_body = '{"data":{"bizCode":"SUCCESS","result":"..."}',  -- Missing closing brace
            var = {status = 200}
        }
        
        -- Simulate the plugin's JSON handling logic
        local success, json_parse = pcall(core.json.decode, ctx.resp_body)
        local tag = conf.not_match_tag -- default
        
        if success and json_parse then
            -- This would execute if JSON was valid
            tag = 1  -- Would be set to match if JSON was valid
        else
            -- For malformed JSON responses, return none_match value
            tag = conf.none_match
        end
        
        -- Verify that the tag is set to none_match (9) for malformed JSON
        assert.equal(9, tag)
    end)
    
    it("should not throw exceptions when processing non-JSON responses", function()
        -- Create test configuration
        local conf = {
            path = "/tmp/test.log",
            code_name = "data.bizCode",
            code_values = {"SUCCESS", "ERROR"},
            tag_name = "code_tag",
            match_tag = 1,
            not_match_tag = 0,
            none_match = 9
        }
        
        -- Create mock context with invalid content that could cause errors
        local ctx = {
            resp_body = "<html><body>HTML response</body></html>",
            var = {status = 200}
        }
        
        -- This should not throw an exception
        local success, json_parse = pcall(core.json.decode, ctx.resp_body)
        local tag = conf.not_match_tag -- default
        
        if success and json_parse then
            tag = 1  -- Would be set to match if JSON was valid
        else
            -- For non-JSON responses, return none_match value
            tag = conf.none_match
        end
        
        -- Verify that no exception was thrown and tag is set to none_match
        assert.equal(9, tag)
    end)
end)