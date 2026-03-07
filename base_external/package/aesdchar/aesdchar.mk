##############################################################
#
# AESDCHAR
#
##############################################################

AESDCHAR_VERSION = a0e2040ebe68f4d7fdb79219223b96dd336fbe20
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
