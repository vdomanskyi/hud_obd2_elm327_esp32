#include "transport/transport.h"

#ifdef OBD_EMULATOR
#include "transport/emulator_transport.h"
#else
#include "transport/auto_transport.h"
#endif

Transport &createTransport() {
#ifdef OBD_EMULATOR
    static EmulatorTransport transport;
#else
    static AutoTransport transport;
#endif
    return transport;
}
