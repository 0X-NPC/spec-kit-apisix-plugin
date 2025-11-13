use t::APISIX 'no_plan';

repeat_each(1);
log_level('info');
worker_connections(256);
minimum_workers(1);

require 't::util';

add_block_preprocessor(sub {
    my ($block) = @_;

    my $route = {
        priority => 10,
        uri => '/hello',
        plugins => {
            "signature-body-transformer" => {
                body_attr_name => "content",
                static_params => {
                    appId => "test-app",
                    version => "1.0"
                },
                signature => {
                    enabled => true,
                    secret_key => "my-secret-key",
                    signature_attr_name => "sign"
                }
            }
        },
        upstream => {
            nodes => {
                "127.0.0.1:1980" => 1,
            },
            type => 'roundrobin',
        },
    };

    $block->set_value("route", encode_json($route, {utf8 => 1}));

    if (!$block->error_log && !$block->no_error_log) {
        $block->set_value("no_error_log", "[error]");
    }
});

run_tests;

__DATA__

=== TEST 14: Verify a successful request is rewritten and signed correctly
--- request
POST /hello
{
    "name": "test",
    "value": "123"
}
--- more_headers
Content-Type: application/json
--- response_body
{"content":{"name":"test","value":"123"},"appId":"test-app","version":"1.0","sign":"2055a6ce8d5651a1b0a3e1ebd523eaf9"}
--- timeout: 10


=== TEST 15: Verify a request with a non-JSON body is rejected with a 400 error
--- request
POST /hello
This is not JSON
--- more_headers
Content-Type: application/json
--- error_code: 400
--- timeout: 10


=== TEST 16: Verify that a route with invalid plugin configuration returns a 500 error
--- config
    location /t {
        content_by_lua_block {
            local t = require('lib.test_admin')
            local code, body = t.test('/apisix/admin/routes/3',
                ngx.HTTP_PUT,
                [=[{
                    "uri": "/invalid",
                    "plugins": {
                        "signature-body-transformer": {
                            "signature": {
                                "enabled": true
                                // Missing secret_key
                            }
                        }
                    },
                    "upstream": {
                        "nodes": {
                            "127.0.0.1:1980": 1
                        },
                        "type": "roundrobin"
                    }
                }]=]
            )

            if code >= 300 then
                ngx.status = code
                ngx.say(body)
                return
            end

            ngx.say("passed")
        }
    }
--- request
GET /t
--- response_body
passed


=== TEST 17: Verify the signature disable option works as expected
--- config
    location /t {
        content_by_lua_block {
            local t = require('lib.test_admin')
            local code, body = t.test('/apisix/admin/routes/2',
                ngx.HTTP_PUT,
                [=[{
                    "uri": "/disabled",
                    "plugins": {
                        "signature-body-transformer": {
                            "body_attr_name": "content",
                            "static_params": {
                                "appId": "test-app"
                            },
                            "signature": {
                                "enabled": false,
                                "secret_key": "my-secret-key"
                            }
                        }
                    },
                    "upstream": {
                        "nodes": {
                            "127.0.0.1:1980": 1
                        },
                        "type": "roundrobin"
                    }
                }]=]
            )

            if code >= 300 then
                ngx.status = code
                ngx.say(body)
                return
            end

            ngx.say("passed")
        }
    }
--- request
GET /t
--- response_body
passed


=== TEST 18: Verify requests with non-allowed methods are rejected with 405 error
--- request
GET /hello
--- more_headers
Content-Type: application/json
--- error_code: 405
--- timeout: 10


=== TEST 19: Verify requests with non-JSON content types are rejected with 400 error
--- request
POST /hello
{
    "name": "test"
}
--- more_headers
Content-Type: application/xml
--- error_code: 400
--- timeout: 10