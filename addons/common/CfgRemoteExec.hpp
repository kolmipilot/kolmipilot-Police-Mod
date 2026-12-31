class CfgRemoteExec {
    class Functions {
        // The only remote call the mod makes. Works also when a mission allows listed functions only.
        class DOUBLES(PREFIX,common_fnc_receiveServerRequest) {
            allowedTargets = 2;
            jip = 0;
        };
    };
};
