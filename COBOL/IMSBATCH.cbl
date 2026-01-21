       IDENTIFICATION DIVISION.
       PROGRAM-ID. IMSBATCH.
       AUTHOR. MAINFRAME-DEMO.
      *****************************************************************
      *  IMS DB BATCH PROGRAM                                          *
      *  DEMONSTRATES: IMS DL/I CALLS, HIERARCHICAL DB, LOGGING        *
      *  PROCESSES CUSTOMER HIERARCHY FROM IMS DATABASE                *
      *****************************************************************
       
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. IBM-ZOS.
       OBJECT-COMPUTER. IBM-ZOS.
       
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT INPUT-FILE
               ASSIGN TO INPUTFL
               FILE STATUS IS WS-INPUT-STATUS.
               
           SELECT OUTPUT-FILE
               ASSIGN TO OUTPUTFL
               FILE STATUS IS WS-OUTPUT-STATUS.
               
           SELECT LOG-FILE
               ASSIGN TO LOGDD
               FILE STATUS IS WS-LOG-STATUS.
       
       DATA DIVISION.
       FILE SECTION.
       
       FD  INPUT-FILE
           RECORDING MODE IS F
           BLOCK CONTAINS 0 RECORDS.
       01  INPUT-REC                PIC X(100).
       
       FD  OUTPUT-FILE
           RECORDING MODE IS F
           BLOCK CONTAINS 0 RECORDS.
       01  OUTPUT-REC               PIC X(500).
       
       FD  LOG-FILE
           RECORDING MODE IS F
           BLOCK CONTAINS 0 RECORDS.
       01  LOG-REC.
           05  LOG-TIMESTAMP        PIC X(26).
           05  FILLER               PIC X(01) VALUE SPACE.
           05  LOG-LEVEL            PIC X(05).
           05  FILLER               PIC X(01) VALUE SPACE.
           05  LOG-MESSAGE          PIC X(100).
       
       WORKING-STORAGE SECTION.
       
      *    COPYBOOK INCLUSIONS
           COPY WSCOPY.
           COPY IMSCOPY.
           
      *    FILE STATUS
       01  WS-FILE-STATUS.
           05  WS-INPUT-STATUS      PIC X(02).
           05  WS-OUTPUT-STATUS     PIC X(02).
           05  WS-LOG-STATUS        PIC X(02).
           
      *    IMS PCB MASKS
       01  WS-CUSTDB-PCB-MASK.
           05  PCB-DBD-NAME         PIC X(08).
           05  PCB-SEG-LEVEL        PIC X(02).
           05  PCB-STATUS-CODE      PIC X(02).
           05  PCB-PROC-OPTIONS     PIC X(04).
           05  PCB-RESERVED         PIC S9(05) COMP.
           05  PCB-SEG-NAME         PIC X(08).
           05  PCB-KEY-LENGTH       PIC S9(05) COMP.
           05  PCB-NUM-SENS-SEGS    PIC S9(05) COMP.
           05  PCB-KEY-FEEDBACK     PIC X(50).
           
      *    IMS I/O AREA
       01  WS-CUST-SEGMENT.
           05  CUST-KEY             PIC X(10).
           05  CUST-NAME            PIC X(50).
           05  CUST-ADDR            PIC X(100).
           05  CUST-PHONE           PIC X(15).
           05  CUST-EMAIL           PIC X(50).
           05  CUST-STATUS          PIC X(01).
           05  CUST-BALANCE         PIC S9(11)V99 COMP-3.
           05  CUST-DATE            PIC X(10).
           05  FILLER               PIC X(55).
           
       01  WS-ACCT-SEGMENT.
           05  ACCT-KEY             PIC X(15).
           05  ACCT-TYPE            PIC X(02).
           05  ACCT-STATUS          PIC X(01).
           05  ACCT-BALANCE         PIC S9(11)V99 COMP-3.
           05  ACCT-OPEN-DATE       PIC X(10).
           05  ACCT-LAST-ACTIVITY   PIC X(10).
           05  FILLER               PIC X(54).
           
       01  WS-TRANS-SEGMENT.
           05  TRANS-KEY            PIC X(20).
           05  TRANS-TYPE           PIC X(02).
           05  TRANS-AMOUNT         PIC S9(11)V99 COMP-3.
           05  TRANS-DATE           PIC X(10).
           05  TRANS-DESC           PIC X(50).
           05  FILLER               PIC X(10).
           
      *    SSA (SEGMENT SEARCH ARGUMENTS)
       01  WS-CUST-SSA.
           05  FILLER               PIC X(08) VALUE 'CUSTSEG '.
           05  FILLER               PIC X(01) VALUE '('.
           05  FILLER               PIC X(10) VALUE 'CUST_KEY  '.
           05  FILLER               PIC X(02) VALUE '= '.
           05  SSA-CUST-KEY         PIC X(10).
           05  FILLER               PIC X(01) VALUE ')'.
           
       01  WS-CUST-UNQUAL-SSA       PIC X(09) VALUE 'CUSTSEG  '.
       01  WS-ACCT-UNQUAL-SSA       PIC X(09) VALUE 'ACCTSEG  '.
       01  WS-TRANS-UNQUAL-SSA      PIC X(09) VALUE 'TRANSSEG '.
       
      *    PROGRAM SWITCHES AND COUNTERS
       01  WS-SWITCHES.
           05  WS-EOF-SW            PIC X(01) VALUE 'N'.
               88  EOF-REACHED      VALUE 'Y'.
               88  NOT-EOF          VALUE 'N'.
           05  WS-DB-EOF-SW         PIC X(01) VALUE 'N'.
               88  DB-EOF           VALUE 'Y'.
               88  NOT-DB-EOF       VALUE 'N'.
           05  WS-ERROR-SW          PIC X(01) VALUE 'N'.
               88  ERROR-OCCURRED   VALUE 'Y'.
               88  NO-ERROR         VALUE 'N'.
               
       01  WS-COUNTERS.
           05  WS-CUST-CNT          PIC 9(09) VALUE 0.
           05  WS-ACCT-CNT          PIC 9(09) VALUE 0.
           05  WS-TRANS-CNT         PIC 9(09) VALUE 0.
           05  WS-ERROR-CNT         PIC 9(09) VALUE 0.
           05  WS-OUTPUT-CNT        PIC 9(09) VALUE 0.
           
      *    DL/I FUNCTION CODES
       01  WS-DLI-FUNCTIONS.
           05  WS-GU                PIC X(04) VALUE 'GU  '.
           05  WS-GN                PIC X(04) VALUE 'GN  '.
           05  WS-GNP               PIC X(04) VALUE 'GNP '.
           05  WS-GHU               PIC X(04) VALUE 'GHU '.
           05  WS-GHN               PIC X(04) VALUE 'GHN '.
           05  WS-GHNP              PIC X(04) VALUE 'GHNP'.
           05  WS-ISRT              PIC X(04) VALUE 'ISRT'.
           05  WS-REPL              PIC X(04) VALUE 'REPL'.
           05  WS-DLET              PIC X(04) VALUE 'DLET'.
           05  WS-CHKP              PIC X(04) VALUE 'CHKP'.
           
      *    TIMESTAMP
       01  WS-CURRENT-TIMESTAMP     PIC X(26).
       
       LINKAGE SECTION.
       
      *    IMS PCB LIST
       01  PCBLIST.
           05  IOPCB-PTR            POINTER.
           05  CUSTDB-PCB-PTR       POINTER.
           05  ACCTDB-PCB-PTR       POINTER.
           
       01  IOPCB.
           05  IOPCB-LTERM          PIC X(08).
           05  FILLER               PIC X(02).
           05  IOPCB-STATUS         PIC X(02).
           05  FILLER               PIC X(20).
           
       01  CUSTDB-PCB.
           05  CUSTPCB-DBD-NAME     PIC X(08).
           05  CUSTPCB-SEG-LEVEL    PIC X(02).
           05  CUSTPCB-STATUS       PIC X(02).
           05  CUSTPCB-PROC-OPT     PIC X(04).
           05  CUSTPCB-RESERVED     PIC S9(05) COMP.
           05  CUSTPCB-SEG-NAME     PIC X(08).
           05  CUSTPCB-KEY-LEN      PIC S9(05) COMP.
           05  CUSTPCB-NUM-SEGS     PIC S9(05) COMP.
           05  CUSTPCB-KEY-FB       PIC X(50).
       
       PROCEDURE DIVISION USING PCBLIST.
       
       0000-MAIN-PROCESS.
      *****************************************************************
      *    MAIN PROCESSING CONTROL                                     *
      *****************************************************************
           SET ADDRESS OF IOPCB TO IOPCB-PTR
           SET ADDRESS OF CUSTDB-PCB TO CUSTDB-PCB-PTR
           
           PERFORM 1000-INITIALIZE
           
           IF NO-ERROR
               PERFORM 2000-PROCESS-DATABASE
                   UNTIL DB-EOF OR ERROR-OCCURRED
           END-IF
           
           PERFORM 3000-TERMINATE
           
           GOBACK
           .
           
       1000-INITIALIZE.
      *****************************************************************
      *    INITIALIZATION ROUTINE                                      *
      *****************************************************************
           PERFORM 1100-OPEN-FILES
           PERFORM 1200-GET-TIMESTAMP
           PERFORM 1300-LOG-START
           .
           
       1100-OPEN-FILES.
      *****************************************************************
      *    OPEN ALL FILES                                              *
      *****************************************************************
           OPEN INPUT INPUT-FILE
           IF WS-INPUT-STATUS NOT = '00'
               MOVE 'ERROR OPENING INPUT FILE' TO LOG-MESSAGE
               MOVE 'ERROR' TO LOG-LEVEL
               PERFORM 9100-WRITE-LOG
               SET ERROR-OCCURRED TO TRUE
           END-IF
           
           OPEN OUTPUT OUTPUT-FILE
           IF WS-OUTPUT-STATUS NOT = '00'
               MOVE 'ERROR OPENING OUTPUT FILE' TO LOG-MESSAGE
               MOVE 'ERROR' TO LOG-LEVEL
               PERFORM 9100-WRITE-LOG
               SET ERROR-OCCURRED TO TRUE
           END-IF
           
           OPEN EXTEND LOG-FILE
           IF WS-LOG-STATUS NOT = '00'
               OPEN OUTPUT LOG-FILE
           END-IF
           .
           
       1200-GET-TIMESTAMP.
      *****************************************************************
      *    GET CURRENT TIMESTAMP                                       *
      *****************************************************************
           ACCEPT WS-CURRENT-TIMESTAMP FROM TIME
           .
           
       1300-LOG-START.
      *****************************************************************
      *    LOG JOB START                                               *
      *****************************************************************
           MOVE 'INFO ' TO LOG-LEVEL
           STRING 'IMS BATCH PROCESSING STARTED AT '
                  WS-CURRENT-TIMESTAMP
                  DELIMITED BY SIZE
                  INTO LOG-MESSAGE
           PERFORM 9100-WRITE-LOG
           .
           
       2000-PROCESS-DATABASE.
      *****************************************************************
      *    MAIN DATABASE PROCESSING LOOP                               *
      *****************************************************************
           PERFORM 2100-GET-NEXT-CUSTOMER
           
           IF NOT DB-EOF AND NO-ERROR
               ADD 1 TO WS-CUST-CNT
               PERFORM 2200-PROCESS-CUSTOMER
               PERFORM 2300-GET-ACCOUNTS
           END-IF
           .
           
       2100-GET-NEXT-CUSTOMER.
      *****************************************************************
      *    GET NEXT CUSTOMER SEGMENT                                   *
      *****************************************************************
           CALL 'CBLTDLI' USING WS-GN
                                CUSTDB-PCB
                                WS-CUST-SEGMENT
                                WS-CUST-UNQUAL-SSA
           
           EVALUATE CUSTPCB-STATUS
               WHEN SPACES
                   CONTINUE
               WHEN 'GB'
                   SET DB-EOF TO TRUE
               WHEN 'GE'
                   SET DB-EOF TO TRUE
               WHEN OTHER
                   STRING 'DL/I ERROR: STATUS=' CUSTPCB-STATUS
                       DELIMITED BY SIZE
                       INTO LOG-MESSAGE
                   MOVE 'ERROR' TO LOG-LEVEL
                   PERFORM 9100-WRITE-LOG
                   ADD 1 TO WS-ERROR-CNT
           END-EVALUATE
           .
           
       2200-PROCESS-CUSTOMER.
      *****************************************************************
      *    PROCESS CUSTOMER SEGMENT                                    *
      *****************************************************************
           INITIALIZE OUTPUT-REC
           
           STRING 'CUST|'
                  CUST-KEY '|'
                  CUST-NAME '|'
                  CUST-ADDR '|'
                  CUST-PHONE '|'
                  CUST-EMAIL '|'
                  CUST-STATUS '|'
                  CUST-DATE
                  DELIMITED BY SIZE
                  INTO OUTPUT-REC
           
           WRITE OUTPUT-REC
           ADD 1 TO WS-OUTPUT-CNT
           
           STRING 'PROCESSED CUSTOMER: ' CUST-KEY
                  DELIMITED BY SIZE
                  INTO LOG-MESSAGE
           MOVE 'DEBUG' TO LOG-LEVEL
           PERFORM 9100-WRITE-LOG
           .
           
       2300-GET-ACCOUNTS.
      *****************************************************************
      *    GET ACCOUNT SEGMENTS FOR CUSTOMER                           *
      *****************************************************************
           PERFORM UNTIL WS-ERROR-SW = 'Y'
               CALL 'CBLTDLI' USING WS-GNP
                                    CUSTDB-PCB
                                    WS-ACCT-SEGMENT
                                    WS-ACCT-UNQUAL-SSA
               
               EVALUATE CUSTPCB-STATUS
                   WHEN SPACES
                       ADD 1 TO WS-ACCT-CNT
                       PERFORM 2310-PROCESS-ACCOUNT
                       PERFORM 2400-GET-TRANSACTIONS
                   WHEN 'GE'
                       EXIT PERFORM
                   WHEN 'GB'
                       EXIT PERFORM
                   WHEN OTHER
                       STRING 'ACCT DL/I ERROR: ' CUSTPCB-STATUS
                           DELIMITED BY SIZE
                           INTO LOG-MESSAGE
                       MOVE 'ERROR' TO LOG-LEVEL
                       PERFORM 9100-WRITE-LOG
                       EXIT PERFORM
               END-EVALUATE
           END-PERFORM
           .
           
       2310-PROCESS-ACCOUNT.
      *****************************************************************
      *    PROCESS ACCOUNT SEGMENT                                     *
      *****************************************************************
           INITIALIZE OUTPUT-REC
           
           STRING 'ACCT|'
                  ACCT-KEY '|'
                  ACCT-TYPE '|'
                  ACCT-STATUS '|'
                  ACCT-OPEN-DATE '|'
                  ACCT-LAST-ACTIVITY
                  DELIMITED BY SIZE
                  INTO OUTPUT-REC
           
           WRITE OUTPUT-REC
           ADD 1 TO WS-OUTPUT-CNT
           .
           
       2400-GET-TRANSACTIONS.
      *****************************************************************
      *    GET TRANSACTION SEGMENTS FOR ACCOUNT                        *
      *****************************************************************
           PERFORM UNTIL WS-ERROR-SW = 'Y'
               CALL 'CBLTDLI' USING WS-GNP
                                    CUSTDB-PCB
                                    WS-TRANS-SEGMENT
                                    WS-TRANS-UNQUAL-SSA
               
               EVALUATE CUSTPCB-STATUS
                   WHEN SPACES
                       ADD 1 TO WS-TRANS-CNT
                       PERFORM 2410-PROCESS-TRANSACTION
                   WHEN 'GE'
                       EXIT PERFORM
                   WHEN 'GB'
                       EXIT PERFORM
                   WHEN OTHER
                       EXIT PERFORM
               END-EVALUATE
           END-PERFORM
           .
           
       2410-PROCESS-TRANSACTION.
      *****************************************************************
      *    PROCESS TRANSACTION SEGMENT                                 *
      *****************************************************************
           INITIALIZE OUTPUT-REC
           
           STRING 'TRAN|'
                  TRANS-KEY '|'
                  TRANS-TYPE '|'
                  TRANS-DATE '|'
                  TRANS-DESC
                  DELIMITED BY SIZE
                  INTO OUTPUT-REC
           
           WRITE OUTPUT-REC
           ADD 1 TO WS-OUTPUT-CNT
           .
           
       3000-TERMINATE.
      *****************************************************************
      *    TERMINATION ROUTINE                                         *
      *****************************************************************
           PERFORM 3100-LOG-STATS
           PERFORM 3200-CLOSE-FILES
           .
           
       3100-LOG-STATS.
      *****************************************************************
      *    LOG PROCESSING STATISTICS                                   *
      *****************************************************************
           PERFORM 1200-GET-TIMESTAMP
           
           MOVE 'INFO ' TO LOG-LEVEL
           
           STRING 'CUSTOMERS PROCESSED: ' WS-CUST-CNT
                  DELIMITED BY SIZE
                  INTO LOG-MESSAGE
           PERFORM 9100-WRITE-LOG
           
           STRING 'ACCOUNTS PROCESSED:  ' WS-ACCT-CNT
                  DELIMITED BY SIZE
                  INTO LOG-MESSAGE
           PERFORM 9100-WRITE-LOG
           
           STRING 'TRANS PROCESSED:     ' WS-TRANS-CNT
                  DELIMITED BY SIZE
                  INTO LOG-MESSAGE
           PERFORM 9100-WRITE-LOG
           
           STRING 'OUTPUT RECORDS:      ' WS-OUTPUT-CNT
                  DELIMITED BY SIZE
                  INTO LOG-MESSAGE
           PERFORM 9100-WRITE-LOG
           
           STRING 'ERRORS:              ' WS-ERROR-CNT
                  DELIMITED BY SIZE
                  INTO LOG-MESSAGE
           PERFORM 9100-WRITE-LOG
           
           STRING 'PROCESSING COMPLETED AT ' WS-CURRENT-TIMESTAMP
                  DELIMITED BY SIZE
                  INTO LOG-MESSAGE
           PERFORM 9100-WRITE-LOG
           .
           
       3200-CLOSE-FILES.
      *****************************************************************
      *    CLOSE ALL FILES                                             *
      *****************************************************************
           CLOSE INPUT-FILE
           CLOSE OUTPUT-FILE
           CLOSE LOG-FILE
           .
           
       9100-WRITE-LOG.
      *****************************************************************
      *    WRITE LOG RECORD                                            *
      *****************************************************************
           PERFORM 1200-GET-TIMESTAMP
           MOVE WS-CURRENT-TIMESTAMP TO LOG-TIMESTAMP
           WRITE LOG-REC
           .
