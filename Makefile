include $(TOPDIR)/rules.mk

PKG_NAME:=LuaVpn
PGK_RELEASE:=1
PKG_VERSION:=1.0.0

include $(INCLUDE_DIR)/package.mk

define Package/LuaVpn
	CATEGORY:=Base system
	TITLE:=LuaVpn
endef

define Package/LuaVpn/description
	Program to read openvpn
endef

define Build/Compile
endef

define Package/LuaVpn/install
	$(INSTALL_DIR) $(1)/usr/lib/lua
	$(INSTALL_DIR) $(1)/etc/init.d
	$(CP) ./files/usr/lib/lua/* $(1)/usr/lib/lua
	$(INSTALL_BIN) ./files/vpn.init $(1)/etc/init.d/vpn
endef

$(eval $(call BuildPackage,LuaVpn))