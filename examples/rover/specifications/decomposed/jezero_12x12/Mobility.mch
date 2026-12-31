MACHINE Mobility
SEES TerrainParameters
SETS STATUS = {MOBILE, BLOCKED, COMPLETE, LOST}
DEFINITIONS
    "../Traversal.def"
VARIABLES pos, mode, incident
INVARIANT
    pos : FREE & mode : STATUS & incident : 0..3
    & (mode = BLOCKED => incident : 1..3)
    & (mode /= BLOCKED => incident = 0)
INITIALISATION pos := BASE || mode := MOBILE || incident := 0
OPERATIONS
    Traverse(dst,grade,outcome) =
        PRE TRAVERSE_ENABLED(pos,mode,dst,grade,outcome)
        THEN
            IF outcome = 0 THEN
                TRAVERSE_ARRIVAL(pos,mode,dst)
            ELSE mode := BLOCKED || incident := grade
            END
        END;
    RecoverMobility(grade,ok) =
        PRE mode = BLOCKED & grade : 1..3 & grade = incident & ok : BOOL
        THEN IF ok = TRUE THEN mode := MOBILE || incident := 0 END END;
    DeclareStranded =
        PRE mode = BLOCKED THEN mode := LOST || incident := 0 END
END
