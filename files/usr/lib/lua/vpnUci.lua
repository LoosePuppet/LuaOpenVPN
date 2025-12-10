require "uci"

local M = {}

function dump(o)
    if type(o) == 'table' then
        local s = '{ '
      for k,v in pairs(o) do
         if type(k) ~= 'number' then k = '"'..k..'"' end
         s = s .. '['..k..'] = ' .. dump(v) .. ','
      end
      return s .. '} '
   else
      return tostring(o)
   end
end

function management(o)
    if o ~= nil then
        for k,v in pairs(o) do
            if string.find(v, "management") then
                local tmp = {}
                for word in v:gmatch("%S+") do table.insert(tmp,word) end
                return tmp
            end
        end
    end
end

local x = uci.cursor()
function M.servers()
    local openvpn = {}
    if x:get_all("openvpn") == nil then
        return openvpn
    end
    for k, v in pairs(x:get_all("openvpn")) do
        local tmp = x:get("openvpn", k, "mode")
        local enabled = x:get("openvpn", k, "enable")
        if tmp ~= nil and tmp == "server" and enabled ~= "0" then
            openvpn[k] = {}
            local extra = x:get("openvpn", k, "extra") 
            local words = management(extra)
            openvpn[k]["name"] = x:get("openvpn", k, "name")
            openvpn[k]["ip"] = words[2]
            openvpn[k]["port"] = words[3]
        end
    end
    return openvpn
end

return M