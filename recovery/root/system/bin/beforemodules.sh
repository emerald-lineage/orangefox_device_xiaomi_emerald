#!/system/bin/sh
# emerald / OrangeFox: run by recovery itself (KernelModuleLoader::Load_Vendor_Modules ->
# RunFoxScript), SYNCHRONOUSLY, after Prepare_Super_Volume and before Decrypt_Data.
#
# Adopts the INSTALLED ROM's release + patch levels (sync-rom-spl.sh late) and, if they
# moved, restarts KeyMint and WAITS for the new instance before returning -- so decrypt
# always talks to a KeyMint that carries the ROM's values.
LOG=/tmp/sync-rom-spl.log
/system/bin/sh /system/bin/sync-rom-spl.sh late
if [ "$(getprop emerald.spl_changed)" = "1" ]; then
    if [ "$(getprop emerald.spl_cache_ok)" = "1" ]; then
        # MITEE TA keeps its keymaster context across HAL restarts and rejects the newer
        # os_patchlevel (rollback protection, code -33). Only a reboot re-configures it;
        # the cache was refreshed above, so early adopts the new values on the next pass.
        echo "beforemodules: SPL values moved, cache refreshed -> rebooting recovery" >>"$LOG"
        sync
        setprop sys.powerctl reboot,recovery
        sleep 30
        exit 0
    fi
    svc=vendor.keymint-mitee
    old=$(getprop init.svc_debug_pid.$svc)
    echo "beforemodules: values moved, restarting $svc (pid '$old')" >>"$LOG"
    setprop ctl.restart $svc
    i=0
    while [ $i -lt 50 ]; do
        new=$(getprop init.svc_debug_pid.$svc)
        [ "$(getprop init.svc.$svc)" = "running" ] && [ -n "$new" ] && [ "$new" != "$old" ] && break
        i=$((i+1)); sleep 0.1
    done
    sleep 1
    echo "beforemodules: $svc pid '$old' -> '$(getprop init.svc_debug_pid.$svc)' after ${i}00 ms (+1 s)" >>"$LOG"
    # keystore2 bound to the OLD KeyMint and negotiated the shared secret with it ONCE, at its
    # own start; it never reconnects. Restart the TEE clients too, so they bind to the new
    # instance. gatekeeper last.
    for c in keystore2 vendor.gatekeeper-mitee; do
        [ "$(getprop init.svc.$c)" = "running" ] || continue
        cold=$(getprop init.svc_debug_pid.$c)
        setprop ctl.restart $c
        j=0
        while [ $j -lt 50 ]; do
            cnew=$(getprop init.svc_debug_pid.$c)
            [ "$(getprop init.svc.$c)" = "running" ] && [ -n "$cnew" ] && [ "$cnew" != "$cold" ] && break
            j=$((j+1)); sleep 0.1
        done
        sleep 1
        echo "beforemodules: $c pid '$cold' -> '$(getprop init.svc_debug_pid.$c)' after ${j}00 ms (+1 s)" >>"$LOG"
    done
    setprop emerald.spl_changed 0
fi
exit 0
