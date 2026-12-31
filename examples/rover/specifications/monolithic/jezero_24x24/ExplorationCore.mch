/* Repeated sorties from a known set of charging stations.
   Successful mission = all designated inspection sites inspected and back at BASE.
   State contains only information needed for future behaviour. */
MACHINE ExplorationCore
SEES TerrainParameters
SETS
    STATUS = {MOBILE, BLOCKED, COMPLETE, LOST}
DEFINITIONS
    ACTIVE ==
        (
            mode : {MOBILE, BLOCKED} /* mission not terminal */
        );
    BUDGET(cost,node) ==
        (
            MONITOR_PCT * battery >= 100 * (cost + CHARGE_ENERGY(node) + RESERVE) /* reserve nearest station access */
        );
    TRAVERSE_OK(dst) ==
        (
            mode = MOBILE /* no active mobility interruption */
            & dst : FREE /* known free destination */
            & pos|->dst : ADJ /* accessible map edge */
            & (pos|->dst : ADJ =>
                (BUDGET(MOVE_E+RECOVER_E,pos) /* nominal source reserve including recovery effort */
                & BUDGET(MOVE_E,dst) /* reserve at destination if successful */
                & battery >= MOVE_E + SAFE_ENERGY(dst)))
        );
    RECOVER_OK ==
        (
            mode = BLOCKED /* mobility recovery needed */
            & battery >= RECOVER_E + SAFE_ENERGY(pos)
            & BUDGET(RECOVER_E,pos) /* remaining station reserve */
        );
    CHARGE_OK ==
        (
            mode = MOBILE /* rover can use docking interface */
            & pos : CHARGERS /* at a charging station */
            & battery < CAP /* not already fully charged */
        )
VARIABLES
    pos, battery, visited, mode, incident
INVARIANT
    pos : FREE /* SL4: obstacle-free position */
    & battery : 1..CAP /* SL1: positive energy */
    & visited <: SCIENCE /* only designated sites physically inspected */
    & mode : STATUS /* nominal, blocked, or terminal */
    & incident : 0..3 /* current mobility exposure class */
    & (mode = BLOCKED => incident : 1..3) /* active mobility incident */
    & (mode /= BLOCKED => incident = 0) /* no active incident otherwise */
    & MONITOR_PCT * battery >= 100 * (CHARGE_ENERGY(pos) + RESERVE) /* nominal access to a charger */
    & (mode = MOBILE => battery >= SAFE_ENERGY(pos))
    & (mode = COMPLETE => (pos = BASE & visited = SCIENCE)) /* completion only on return with all inspections */
    & ((pos = BASE & visited = SCIENCE) => mode = COMPLETE) /* mission stops when complete */
INITIALISATION
    pos := BASE /* initially docked at home */
    || battery := CAP /* fully charged */
    || visited := {} /* no inspection yet */
    || mode := MOBILE /* active mission */
    || incident := 0 /* no terrain incident */
OPERATIONS
    /* Destination is controlled; grade is determined by the map. */
    Traverse(dst,grade,outcome) =
        PRE
            ACTIVE /* mission in progress */
            & dst : FREE /* destination type */
            & TRAVERSE_OK(dst) /* energy for any outcome */
            & grade : 1..3 /* terrain exposure type */
            & grade = max({ZONE_RISK(pos), ZONE_RISK(dst)}) /* most exposed of the two zones; fixed context */
            & outcome : 0..1 /* arrival or terrain-induced interruption */
        THEN
            battery := battery - MOVE_E /* attempt consumes reference energy */
            || IF outcome = 0 /* successful arrival */
               THEN
                   pos := dst /* enter destination */
                   || visited := visited \/ ({dst} /\ SCIENCE) /* record designated sites only; transit not stored */
                   || IF dst = BASE /* returning to home base */
                      THEN
                          IF visited = SCIENCE /* all designated sites already inspected */
                          THEN
                              mode := COMPLETE /* return ends mission */
                          END
                      END
               ELSE /* terrain-induced interruption */
                   mode := BLOCKED /* non-arrival at source abstraction */
                   || incident := grade /* retain exposure */
               END
        END;

    /* Self-recovery manoeuvre; unsuccessful attempts consume energy. */
    RecoverMobility(grade,ok) =
        PRE
            ACTIVE /* mission in progress */
            & RECOVER_OK /* energy permits recovery */
            & grade : 1..3 /* incident type */
            & grade = incident /* fixed context */
            & ok : BOOL /* stochastic outcome */
        THEN
            battery := battery - RECOVER_E /* recovery uses energy */
            || IF ok = TRUE /* mobility restored at source */
               THEN
                   mode := MOBILE /* resume navigation */
                   || incident := 0 /* clear incident */
               END
        END;

    /* Full recharge abstraction: no mission reset or artificial deadline. */
    Recharge =
        PRE
            ACTIVE /* mission not terminal */
            & CHARGE_OK /* docking and charge needed */
        THEN
            battery := CAP /* restore battery */
        END;

    /* Explicit stranded terminal: remaining energy cannot recover mobility
       while preserving the nominal guarded path to a charger. No voluntary exit. */
    DeclareStranded =
        PRE
            mode = BLOCKED /* only after terrain-induced immobilisation */
            & not(RECOVER_OK) /* no admissible self-recovery */
        THEN
            mode := LOST /* operational loss, not an intrinsic hardware failure */
            || incident := 0 /* clear active incident marker */
        END
END
