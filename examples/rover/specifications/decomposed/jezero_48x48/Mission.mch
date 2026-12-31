MACHINE Mission
SEES TerrainParameters
SETS STATUS = {MOBILE, BLOCKED, COMPLETE, LOST}
DEFINITIONS
    "../Traversal.def"
VARIABLES pos, mode, visited
INVARIANT
    pos : FREE & mode : STATUS & visited <: SCIENCE
    & (mode = COMPLETE => (pos = BASE & visited = SCIENCE))
    & ((pos = BASE & visited = SCIENCE) => mode = COMPLETE)
INITIALISATION pos := BASE || mode := MOBILE || visited := {}
OPERATIONS
    Traverse(dst,grade,outcome) =
        PRE TRAVERSE_ENABLED(pos,mode,dst,grade,outcome)
        THEN
            IF outcome = 0 THEN
                pos := dst || visited := visited \/ ({dst} /\ SCIENCE) ||
                IF dst = BASE & visited = SCIENCE THEN mode := COMPLETE END
            ELSE mode := BLOCKED
            END
        END;
    /* Passive observation of the shared operational mode.
       Not a decision: synchronized with an active operation by BReinCLI. */
    ObserveMode(nextMode) =
        PRE mode = BLOCKED & nextMode : {BLOCKED, MOBILE, LOST}
        THEN mode := nextMode END
END
