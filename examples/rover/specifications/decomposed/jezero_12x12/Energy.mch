MACHINE Energy
SEES TerrainParameters
SETS STATUS = {MOBILE, BLOCKED, COMPLETE, LOST}
DEFINITIONS
    "../Traversal.def";
    BUDGET(cost,node) ==
        (MONITOR_PCT * battery >= 100 * (cost + CHARGE_ENERGY(node) + RESERVE));
    RECOVER_OK ==
        (mode = BLOCKED & battery >= RECOVER_E + SAFE_ENERGY(pos)
         & BUDGET(RECOVER_E,pos))
VARIABLES pos, mode, battery
INVARIANT
    pos : FREE & mode : STATUS & battery : 1..CAP
    & MONITOR_PCT * battery >= 100 * (CHARGE_ENERGY(pos) + RESERVE)
    & (mode = MOBILE => battery >= SAFE_ENERGY(pos))
INITIALISATION pos := BASE || mode := MOBILE || battery := CAP
OPERATIONS
    Traverse(dst,grade,outcome) =
        PRE TRAVERSE_TARGET(pos,mode,dst)
            & (pos|->dst : ADJ =>
                (BUDGET(MOVE_E+RECOVER_E,pos)
                 & BUDGET(MOVE_E,dst)
                 & battery >= MOVE_E + SAFE_ENERGY(dst)))
            & TRAVERSE_PARAMETERS(pos,dst,grade,outcome)
        THEN battery := battery - MOVE_E
             || TRAVERSE_RESULT(pos,mode,dst,outcome)
        END;
    RecoverMobility(grade,ok) =
        PRE RECOVER_OK & grade : 1..3 & ok : BOOL
        THEN battery := battery - RECOVER_E ||
             IF ok = TRUE THEN mode := MOBILE END
        END;
    Recharge =
        PRE mode = MOBILE & pos : CHARGERS & battery < CAP
        THEN battery := CAP END;
    DeclareStranded =
        PRE mode = BLOCKED & not(RECOVER_OK) THEN mode := LOST END
END
