      *****************************************************************
      *  WSCOPY - WORKING STORAGE COMMON COPYBOOK                      *
      *  CONTAINS COMMON VARIABLES USED ACROSS PROGRAMS                *
      *  VERSION: 1.0                                                  *
      *****************************************************************
      *
      *    COMMON CONSTANTS
       01  WS-CONSTANTS.
           05  WS-PROGRAM-NAME      PIC X(08) VALUE 'UNKNOWN '.
           05  WS-VERSION           PIC X(08) VALUE '01.00.00'.
           05  WS-COMPANY-NAME      PIC X(30) VALUE 'MAINFRAME DEMO INC.'.
           05  WS-MAX-RECORDS       PIC 9(09) VALUE 999999999.
           05  WS-COMMIT-FREQ       PIC 9(05) VALUE 1000.
      *
      *    RETURN CODES
       01  WS-RETURN-CODES.
           05  WS-RC-SUCCESS        PIC S9(04) COMP VALUE 0.
           05  WS-RC-WARNING        PIC S9(04) COMP VALUE 4.
           05  WS-RC-ERROR          PIC S9(04) COMP VALUE 8.
           05  WS-RC-SEVERE         PIC S9(04) COMP VALUE 12.
           05  WS-RC-ABEND          PIC S9(04) COMP VALUE 16.
      *
      *    ABEND CODES
       01  WS-ABEND-CODES.
           05  WS-ABEND-FILE        PIC X(04) VALUE 'U001'.
           05  WS-ABEND-DB2         PIC X(04) VALUE 'U002'.
           05  WS-ABEND-VSAM        PIC X(04) VALUE 'U003'.
           05  WS-ABEND-IMS         PIC X(04) VALUE 'U004'.
           05  WS-ABEND-CICS        PIC X(04) VALUE 'U005'.
           05  WS-ABEND-LOGIC       PIC X(04) VALUE 'U999'.
      *
      *    DATE/TIME WORK AREAS
       01  WS-DATE-TIME-WORK.
           05  WS-CURRENT-DATE.
               10  WS-CURR-YEAR    PIC 9(04).
               10  WS-CURR-MONTH   PIC 9(02).
               10  WS-CURR-DAY     PIC 9(02).
           05  WS-CURRENT-TIME.
               10  WS-CURR-HOUR    PIC 9(02).
               10  WS-CURR-MIN     PIC 9(02).
               10  WS-CURR-SEC     PIC 9(02).
               10  WS-CURR-HUND    PIC 9(02).
           05  WS-FORMATTED-DATE   PIC X(10).
           05  WS-FORMATTED-TIME   PIC X(08).
           05  WS-JULIAN-DATE      PIC 9(07).
      *
      *    GENERAL PURPOSE WORK AREAS
       01  WS-WORK-AREAS.
           05  WS-WORK-NUM1        PIC S9(15)V99 COMP-3.
           05  WS-WORK-NUM2        PIC S9(15)V99 COMP-3.
           05  WS-WORK-NUM-EDIT    PIC Z,ZZZ,ZZZ,ZZ9.99-.
           05  WS-WORK-ALPHA1      PIC X(100).
           05  WS-WORK-ALPHA2      PIC X(100).
           05  WS-WORK-INDEX       PIC S9(08) COMP.
           05  WS-WORK-LENGTH      PIC S9(08) COMP.
           05  WS-WORK-POINTER     PIC S9(08) COMP.
      *
      *    ERROR MESSAGE WORK AREA
       01  WS-ERROR-WORK.
           05  WS-ERR-MODULE       PIC X(08).
           05  WS-ERR-SECTION      PIC X(30).
           05  WS-ERR-CODE         PIC X(04).
           05  WS-ERR-DESC         PIC X(100).
           05  WS-ERR-SEVERITY     PIC X(01).
               88  SEV-INFO        VALUE 'I'.
               88  SEV-WARNING     VALUE 'W'.
               88  SEV-ERROR       VALUE 'E'.
               88  SEV-FATAL       VALUE 'F'.
      *
      *    STATISTICS ACCUMULATORS
       01  WS-STATISTICS.
           05  WS-STAT-START-TIME  PIC 9(08).
           05  WS-STAT-END-TIME    PIC 9(08).
           05  WS-STAT-ELAPSED     PIC 9(08).
           05  WS-STAT-READS       PIC 9(12).
           05  WS-STAT-WRITES      PIC 9(12).
           05  WS-STAT-UPDATES     PIC 9(12).
           05  WS-STAT-DELETES     PIC 9(12).
           05  WS-STAT-ERRORS      PIC 9(12).
           05  WS-STAT-WARNINGS    PIC 9(12).
      *
