#!/usr/bin/lua
require "ubus"
require "uloop"
local vpn = require "vpnManage"
local uci = require "vpnUci"

function main()
    local servers = uci.servers()
    if next(servers) == nil then
        return
    end
    uloop.init()
    local conn = ubus.connect()
    if not conn then
        error("Failed to connect to ubus")
    end
    local methods = {}
    for k, v in pairs(servers) do
        local name = "openvpn."..v["name"]
        methods[name] = {
            status = {
                function(req)
                    local client = vpn.status(v["ip"], v["port"])
                    conn:reply(req, {clients=client})
                    print("Call to function 'status'")
                end, {}
            },
            kill = {
                function(req, client)
                    print(client["client"])
                    vpn.kill(v["ip"],v["port"],client["client"])
                    print("call to function 'kill'")
                end, {client = ubus.STRING}
            }
        }
    end
    conn:add(methods)
    uloop.run()
end

main()