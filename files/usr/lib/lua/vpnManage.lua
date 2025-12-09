local socket = require("socket")

local tcp = assert(socket.tcp())

local vpn = {}

function vpn.status(ip, port)
    tcp:connect(ip, port)
    local clients = {}
    local s, status, partial = tcp:receive()
    tcp:send("status\n")
    while true do
        local s, status, partial = tcp:receive()
        if status == "closed" then
            break
        end
        if s == "Common Name,Real Address,Bytes Received,Bytes Sent,Connected Since" then
            break
        end
    end
    local i = 1
    while true do
        local s, status, partial = tcp:receive()
        if status == "closed" then
            break
        end
        if s == "ROUTING TABLE" then
            break
        end
        clients[i] = {}
        client, addr, rx, tx, conn = s:match("([^,]+),([^,]+),([^,]+),([^,]+),([^,]+)")
        clients[i]["client"] = client
        ip_addr, port_num = addr:match("([^:]+):([^:]+)")
        clients[i]["ip"] = ip_addr
        clients[i]["port"] = port_num
        clients[i]["rx"] = rx
        clients[i]["tx"] = tx
        clients[i]["conn_since"] = conn
        for key, value in pairs(clients[i]) do
            print(key, value)
        end
        i = i + 1
    end
    return clients
end

function vpn.kill(ip, port, client)
    tcp:connect(ip, port)
    tcp:receive()
    local command = "kill "..client.."\n"
    tcp:send(command)
end

return vpn