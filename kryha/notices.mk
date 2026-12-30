# Limit the pragma exception to the two smcinvoke objects.
CFLAGS_vendor/securemsm/smcinvoke/compat/smcinvoke.o += -Wno-\#pragma-messages
CFLAGS_vendor/securemsm/smcinvoke/compat/smcinvoke_kernel.o += -Wno-\#pragma-messages
