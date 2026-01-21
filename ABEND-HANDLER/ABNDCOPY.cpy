      *****************************************************************
      *  ABNDCOPY - ABEND HANDLER COPYBOOK                             *
      *  CONTAINS STRUCTURES FOR ABEND HANDLING                        *
      *  VERSION: 1.0                                                  *
      *****************************************************************
      *
      *    ABEND INFORMATION STRUCTURE
       01  ABEND-INFO.
           05  ABEND-CODE           PIC X(04).
           05  ABEND-REASON         PIC X(04).
           05  ABEND-PROGRAM        PIC X(08).
           05  ABEND-OFFSET         PIC X(08).
           05  ABEND-PSW            PIC X(16).
           05  ABEND-TIMESTAMP      PIC X(26).
           05  ABEND-JOBNAME        PIC X(08).
           05  ABEND-STEPNAME       PIC X(08).
           05  ABEND-PROCSTEP       PIC X(08).
           05  ABEND-MESSAGE        PIC X(200).
      *
      *    REGISTER SAVE AREA
       01  REGISTER-SAVE-AREA.
           05  REG-SAVE OCCURS 16 TIMES
                                    PIC X(08).
      *
      *    ABEND HANDLER RETURN CODES
       01  ABEND-RETURN-CODES.
           05  ABND-RC-SUCCESS      PIC S9(04) COMP VALUE 0.
           05  ABND-RC-RECOVERED    PIC S9(04) COMP VALUE 4.
           05  ABND-RC-FAILED       PIC S9(04) COMP VALUE 8.
           05  ABND-RC-PERCOLATE    PIC S9(04) COMP VALUE 12.
      *
      *    COMMON ABEND CODES
       01  COMMON-ABEND-CODES.
           05  ABND-S0C1            PIC X(04) VALUE 'S0C1'.
           05  ABND-S0C4            PIC X(04) VALUE 'S0C4'.
           05  ABND-S0C7            PIC X(04) VALUE 'S0C7'.
           05  ABND-S0CB            PIC X(04) VALUE 'S0CB'.
           05  ABND-S222            PIC X(04) VALUE 'S222'.
           05  ABND-S322            PIC X(04) VALUE 'S322'.
           05  ABND-S806            PIC X(04) VALUE 'S806'.
           05  ABND-S80A            PIC X(04) VALUE 'S80A'.
           05  ABND-S913            PIC X(04) VALUE 'S913'.
           05  ABND-SB37            PIC X(04) VALUE 'SB37'.
           05  ABND-SD37            PIC X(04) VALUE 'SD37'.
           05  ABND-SE37            PIC X(04) VALUE 'SE37'.
      *
      *    ESTAE RECOVERY AREA
       01  ESTAE-RECOVERY-AREA.
           05  ESTAE-PARAM-AREA     PIC X(256).
           05  ESTAE-RETRY-ADDR     POINTER.
           05  ESTAE-RETRY-CNT      PIC S9(04) COMP VALUE 0.
           05  ESTAE-MAX-RETRY      PIC S9(04) COMP VALUE 3.
      *
