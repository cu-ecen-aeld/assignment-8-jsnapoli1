##############################################################
#
# AESDCHAR
#
##############################################################

AESDCHAR_VERSION = 6bf21933a0493c7213f12519ddfd32c25d3961ad
AESDCHAR_SITE = git@github.com:cu-ecen-aeld/assignments-3-and-later-jsnapoli1.git
AESDCHAR_SITE_METHOD = git
AESDCHAR_GIT_SUBMODULES = YES

# Build only the aesd-char-driver subdirectory as a kernel module.
AESDCHAR_MODULE_SUBDIRS = aesd-char-driver

# Install the init script that loads the module at boot.
define AESDCHAR_INSTALL_TARGET_CMDS
	$(INSTALL) -d $(TARGET_DIR)/etc/init.d
	$(INSTALL) -m 0755 $(BR2_EXTERNAL_project_base_PATH)/package/aesdchar/S98aesdchar \
		$(TARGET_DIR)/etc/init.d/S98aesdchar
endef

$(eval $(kernel-module))
$(eval $(generic-package))
