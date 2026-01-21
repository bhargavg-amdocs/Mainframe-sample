       IDENTIFICATION DIVISION.
       PROGRAM-ID. CUSTEXTR.
       AUTHOR. MAINFRAME-DEMO.
      *****************************************************************
      *  CUSTOMER EXTRACTION PROGRAM                                   *
      *  DEMONSTRATES: DB2, VSAM, LOGGING, ERROR HANDLING              *
      *  EXTRACTS CUSTOMER DATA FROM DB2 AND WRITES TO VSAM/FILE       *
      *****************************************************************
       
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. IBM-ZOS.
       OBJECT-COMPUTER. IBM-ZOS.
       
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
      *    OUTPUT FILE FOR CUSTOMER EXTRACT
           SELECT CUST-OUTPUT-FILE
               ASSIGN TO CUSTFILE
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-CUST-FILE-STATUS.
               
      *    ERROR FILE FOR REJECTED RECORDS
           SELECT ERROR-FILE
               ASSIGN TO ERRFILE
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-ERR-FILE-STATUS.
               
      *    LOG FILE FOR PROCESSING MESSAGES
           SELECT LOG-FILE
               ASSIGN TO LOGDD
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-LOG-FILE-STATUS.
               
      *    VSAM KSDS FOR CUSTOMER MASTER
           SELECT VSAM-CUST-FILE
               ASSIGN TO CUSTVSAM
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS VSAM-CUST-KEY
               FILE STATUS IS WS-VSAM-STATUS.
       
       DATA DIVISION.
       FILE SECTION.
       
       FD  CUST-OUTPUT-FILE
           RECORDING MODE IS F
           BLOCK CONTAINS 0 RECORDS.
       01  CUST-OUTPUT-REC.
           COPY CUSTREC.
           
       FD  ERROR-FILE
           RECORDING MODE IS F
           BLOCK CONTAINS 0 RECORDS.
       01  ERROR-REC.
           05  ERR-TIMESTAMP        PIC X(26).
           05  ERR-CUST-ID          PIC X(10).
           05  ERR-CODE             PIC X(04).
           05  ERR-MESSAGE          PIC X(160).
           
       FD  LOG-FILE
           RECORDING MODE IS F
           BLOCK CONTAINS 0 RECORDS.
       01  LOG-REC.
           05  LOG-TIMESTAMP        PIC X(26).
           05  FILLER               PIC X(01) VALUE SPACE.
           05  LOG-LEVEL            PIC X(05).
           05  FILLER               PIC X(01) VALUE SPACE.
           05  LOG-MESSAGE          PIC X(100).
           
       FD  VSAM-CUST-FILE.
       01  VSAM-CUST-REC.
           05  VSAM-CUST-KEY        PIC X(10).
           05  VSAM-CUST-NAME       PIC X(50).
           05  VSAM-CUST-ADDR       PIC X(100).
           05  VSAM-CUST-PHONE      PIC X(15).
           05  VSAM-CUST-EMAIL      PIC X(50).
           05  VSAM-CUST-STATUS     PIC X(01).
           05  VSAM-CUST-BALANCE    PIC S9(11)V99 COMP-3.
           05  VSAM-CUST-DATE       PIC X(10).
           05  FILLER               PIC X(257).
       
       WORKING-STORAGE SECTION.
       
      *    COPYBOOK INCLUSIONS
           COPY WSCOPY.
           COPY SQLCOPY.
           
      *    DB2 SQLCA
           EXEC SQL INCLUDE SQLCA END-EXEC.
           
      *    DB2 DCLGEN FOR CUSTOMER TABLE
           EXEC SQL INCLUDE CUSTDCLG END-EXEC.
           
      *    FILE STATUS VARIABLES
       01  WS-CUST-FILE-STATUS      PIC X(02).
       01  WS-ERR-FILE-STATUS       PIC X(02).
       01  WS-LOG-FILE-STATUS       PIC X(02).
       01  WS-VSAM-STATUS           PIC X(02).
       
      *    PROGRAM SWITCHES AND COUNTERS
       01  WS-SWITCHES.
           05  WS-EOF-SW            PIC X(01) VALUE 'N'.
               88  EOF-REACHED      VALUE 'Y'.
               88  NOT-EOF          VALUE 'N'.
           05  WS-ERROR-SW          PIC X(01) VALUE 'N'.
               88  ERROR-OCCURRED   VALUE 'Y'.
               88  NO-ERROR         VALUE 'N'.
           05  WS-VSAM-EOF-SW       PIC X(01) VALUE 'N'.
               88  VSAM-EOF         VALUE 'Y'.
               
       01  WS-COUNTERS.
           05  WS-READ-CNT          PIC 9(09) VALUE 0.
           05  WS-WRITE-CNT         PIC 9(09) VALUE 0.
           05  WS-ERROR-CNT         PIC 9(09) VALUE 0.
           05  WS-VSAM-CNT          PIC 9(09) VALUE 0.
           
      *    DATE/TIME WORK AREAS
       01  WS-CURRENT-TIMESTAMP     PIC X(26).
       01  WS-DATE-TIME.
           05  WS-DATE              PIC X(10).
           05  WS-TIME              PIC X(08).
           
      *    ERROR HANDLING
       01  WS-ERROR-INFO.
           05  WS-ERR-PROGRAM       PIC X(08).
           05  WS-ERR-PARAGRAPH     PIC X(30).
           05  WS-ERR-SQLCODE       PIC S9(09).
           05  WS-ERR-SQLERRM       PIC X(70).
           
      *    DB2 HOST VARIABLES
       01  WS-HOST-VARS.
           05  HV-CUST-ID           PIC X(10).
           05  HV-CUST-NAME         PIC X(50).
           05  HV-CUST-ADDR         PIC X(100).
           05  HV-CUST-PHONE        PIC X(15).
           05  HV-CUST-EMAIL        PIC X(50).
           05  HV-CUST-STATUS       PIC X(01).
           05  HV-CUST-BALANCE      PIC S9(11)V99.
           05  HV-CUST-DATE         PIC X(10).
           
       01  WS-NULL-INDICATORS.
           05  NI-CUST-ID           PIC S9(04) COMP.
           05  NI-CUST-NAME         PIC S9(04) COMP.
           05  NI-CUST-ADDR         PIC S9(04) COMP.
           05  NI-CUST-PHONE        PIC S9(04) COMP.
           05  NI-CUST-EMAIL        PIC S9(04) COMP.
           05  NI-CUST-STATUS       PIC S9(04) COMP.
           05  NI-CUST-BALANCE      PIC S9(04) COMP.
           05  NI-CUST-DATE         PIC S9(04) COMP.
           
      *    DB2 CURSOR DECLARATION
           EXEC SQL DECLARE CUST_CURSOR CURSOR FOR
               SELECT CUST_ID,
                      CUST_NAME,
                      CUST_ADDR,
                      CUST_PHONE,
                      CUST_EMAIL,
                      CUST_STATUS,
                      CUST_BALANCE,
                      CUST_DATE
               FROM CUSTDB.CUSTOMER
               WHERE CUST_STATUS = 'A'
               ORDER BY CUST_ID
           END-EXEC.
       
       PROCEDURE DIVISION.
       
       0000-MAIN-PROCESS.
      *****************************************************************
      *    MAIN PROCESSING CONTROL                                     *
      *****************************************************************
           PERFORM 1000-INITIALIZE
           IF NO-ERROR
               PERFORM 2000-PROCESS-CUSTOMERS
                   UNTIL EOF-REACHED OR ERROR-OCCURRED
           END-IF
           PERFORM 3000-TERMINATE
           GOBACK
           .
           
       1000-INITIALIZE.
      *****************************************************************
      *    INITIALIZATION ROUTINE                                      *
      *****************************************************************
           MOVE 'CUSTEXTR'          TO WS-ERR-PROGRAM
           MOVE '1000-INITIALIZE'   TO WS-ERR-PARAGRAPH
           
           PERFORM 1100-OPEN-FILES
           PERFORM 1200-GET-TIMESTAMP
           PERFORM 1300-LOG-START
           PERFORM 1400-OPEN-DB2-CURSOR
           .
           
       1100-OPEN-FILES.
      *****************************************************************
      *    OPEN ALL FILES                                              *
      *****************************************************************
           OPEN OUTPUT CUST-OUTPUT-FILE
           IF WS-CUST-FILE-STATUS NOT = '00'
               MOVE 'ERROR OPENING CUSTOMER OUTPUT FILE'
                   TO LOG-MESSAGE
               PERFORM 9100-WRITE-LOG
               SET ERROR-OCCURRED TO TRUE
           END-IF
           
           OPEN OUTPUT ERROR-FILE
           IF WS-ERR-FILE-STATUS NOT = '00'
               MOVE 'ERROR OPENING ERROR FILE'
                   TO LOG-MESSAGE
               PERFORM 9100-WRITE-LOG
               SET ERROR-OCCURRED TO TRUE
           END-IF
           
           OPEN EXTEND LOG-FILE
           IF WS-LOG-FILE-STATUS NOT = '00'
               OPEN OUTPUT LOG-FILE
           END-IF
           
           OPEN I-O VSAM-CUST-FILE
           IF WS-VSAM-STATUS NOT = '00' AND '97'
               MOVE 'ERROR OPENING VSAM FILE'
                   TO LOG-MESSAGE
               PERFORM 9100-WRITE-LOG
               SET ERROR-OCCURRED TO TRUE
           END-IF
           .
           
       1200-GET-TIMESTAMP.
      *****************************************************************
      *    GET CURRENT TIMESTAMP                                       *
      *****************************************************************
           EXEC SQL
               SET :WS-CURRENT-TIMESTAMP = CURRENT TIMESTAMP
           END-EXEC
           .
           
       1300-LOG-START.
      *****************************************************************
      *    LOG JOB START                                               *
      *****************************************************************
           MOVE 'INFO ' TO LOG-LEVEL
           STRING 'CUSTOMER EXTRACTION STARTED AT '
                  WS-CURRENT-TIMESTAMP
                  DELIMITED BY SIZE
                  INTO LOG-MESSAGE
           PERFORM 9100-WRITE-LOG
           .
           
       1400-OPEN-DB2-CURSOR.
      *****************************************************************
      *    OPEN DB2 CURSOR                                             *
      *****************************************************************
           EXEC SQL OPEN CUST_CURSOR END-EXEC
           
           IF SQLCODE NOT = 0
               MOVE SQLCODE TO WS-ERR-SQLCODE
               MOVE SQLERRMC TO WS-ERR-SQLERRM
               STRING 'DB2 CURSOR OPEN ERROR: SQLCODE='
                      WS-ERR-SQLCODE
                      DELIMITED BY SIZE
                      INTO LOG-MESSAGE
               MOVE 'ERROR' TO LOG-LEVEL
               PERFORM 9100-WRITE-LOG
               SET ERROR-OCCURRED TO TRUE
           END-IF
           .
           
       2000-PROCESS-CUSTOMERS.
      *****************************************************************
      *    MAIN CUSTOMER PROCESSING LOOP                               *
      *****************************************************************
           MOVE '2000-PROCESS-CUSTOMERS' TO WS-ERR-PARAGRAPH
           
           PERFORM 2100-FETCH-CUSTOMER
           
           IF NOT EOF-REACHED AND NO-ERROR
               ADD 1 TO WS-READ-CNT
               PERFORM 2200-VALIDATE-CUSTOMER
               IF NO-ERROR
                   PERFORM 2300-WRITE-OUTPUT
                   PERFORM 2400-UPDATE-VSAM
               ELSE
                   PERFORM 2500-WRITE-ERROR
               END-IF
               SET NO-ERROR TO TRUE
           END-IF
           .
           
       2100-FETCH-CUSTOMER.
      *****************************************************************
      *    FETCH NEXT CUSTOMER FROM DB2                                *
      *****************************************************************
           EXEC SQL FETCH CUST_CURSOR INTO
               :HV-CUST-ID      :NI-CUST-ID,
               :HV-CUST-NAME    :NI-CUST-NAME,
               :HV-CUST-ADDR    :NI-CUST-ADDR,
               :HV-CUST-PHONE   :NI-CUST-PHONE,
               :HV-CUST-EMAIL   :NI-CUST-EMAIL,
               :HV-CUST-STATUS  :NI-CUST-STATUS,
               :HV-CUST-BALANCE :NI-CUST-BALANCE,
               :HV-CUST-DATE    :NI-CUST-DATE
           END-EXEC
           
           EVALUATE SQLCODE
               WHEN 0
                   CONTINUE
               WHEN 100
                   SET EOF-REACHED TO TRUE
               WHEN OTHER
                   MOVE SQLCODE TO WS-ERR-SQLCODE
                   STRING 'DB2 FETCH ERROR: SQLCODE='
                          WS-ERR-SQLCODE
                          DELIMITED BY SIZE
                          INTO LOG-MESSAGE
                   MOVE 'ERROR' TO LOG-LEVEL
                   PERFORM 9100-WRITE-LOG
                   SET ERROR-OCCURRED TO TRUE
           END-EVALUATE
           .
           
       2200-VALIDATE-CUSTOMER.
      *****************************************************************
      *    VALIDATE CUSTOMER DATA                                      *
      *****************************************************************
           IF HV-CUST-ID = SPACES OR LOW-VALUES
               MOVE 'E001' TO ERR-CODE
               MOVE 'CUSTOMER ID IS BLANK' TO ERR-MESSAGE
               SET ERROR-OCCURRED TO TRUE
           END-IF
           
           IF HV-CUST-NAME = SPACES OR LOW-VALUES
               MOVE 'E002' TO ERR-CODE
               MOVE 'CUSTOMER NAME IS BLANK' TO ERR-MESSAGE
               SET ERROR-OCCURRED TO TRUE
           END-IF
           
           IF HV-CUST-BALANCE < 0
               MOVE 'E003' TO ERR-CODE
               MOVE 'CUSTOMER BALANCE IS NEGATIVE' TO ERR-MESSAGE
               SET ERROR-OCCURRED TO TRUE
           END-IF
           .
           
       2300-WRITE-OUTPUT.
      *****************************************************************
      *    WRITE CUSTOMER TO OUTPUT FILE                               *
      *****************************************************************
           INITIALIZE CUST-OUTPUT-REC
           MOVE HV-CUST-ID      TO CR-CUST-ID
           MOVE HV-CUST-NAME    TO CR-CUST-NAME
           MOVE HV-CUST-ADDR    TO CR-CUST-ADDR
           MOVE HV-CUST-PHONE   TO CR-CUST-PHONE
           MOVE HV-CUST-EMAIL   TO CR-CUST-EMAIL
           MOVE HV-CUST-STATUS  TO CR-CUST-STATUS
           MOVE HV-CUST-BALANCE TO CR-CUST-BALANCE
           MOVE HV-CUST-DATE    TO CR-CUST-DATE
           
           WRITE CUST-OUTPUT-REC
           
           IF WS-CUST-FILE-STATUS = '00'
               ADD 1 TO WS-WRITE-CNT
           ELSE
               MOVE 'E004' TO ERR-CODE
               STRING 'FILE WRITE ERROR: STATUS='
                      WS-CUST-FILE-STATUS
                      DELIMITED BY SIZE
                      INTO ERR-MESSAGE
               SET ERROR-OCCURRED TO TRUE
           END-IF
           .
           
       2400-UPDATE-VSAM.
      *****************************************************************
      *    UPDATE OR ADD VSAM RECORD                                   *
      *****************************************************************
           MOVE HV-CUST-ID      TO VSAM-CUST-KEY
           
           READ VSAM-CUST-FILE
               KEY IS VSAM-CUST-KEY
               INVALID KEY
                   PERFORM 2410-ADD-VSAM
               NOT INVALID KEY
                   PERFORM 2420-REWRITE-VSAM
           END-READ
           .
           
       2410-ADD-VSAM.
      *****************************************************************
      *    ADD NEW VSAM RECORD                                         *
      *****************************************************************
           INITIALIZE VSAM-CUST-REC
           MOVE HV-CUST-ID      TO VSAM-CUST-KEY
           MOVE HV-CUST-NAME    TO VSAM-CUST-NAME
           MOVE HV-CUST-ADDR    TO VSAM-CUST-ADDR
           MOVE HV-CUST-PHONE   TO VSAM-CUST-PHONE
           MOVE HV-CUST-EMAIL   TO VSAM-CUST-EMAIL
           MOVE HV-CUST-STATUS  TO VSAM-CUST-STATUS
           MOVE HV-CUST-BALANCE TO VSAM-CUST-BALANCE
           MOVE HV-CUST-DATE    TO VSAM-CUST-DATE
           
           WRITE VSAM-CUST-REC
           
           IF WS-VSAM-STATUS = '00'
               ADD 1 TO WS-VSAM-CNT
           END-IF
           .
           
       2420-REWRITE-VSAM.
      *****************************************************************
      *    UPDATE EXISTING VSAM RECORD                                 *
      *****************************************************************
           MOVE HV-CUST-NAME    TO VSAM-CUST-NAME
           MOVE HV-CUST-ADDR    TO VSAM-CUST-ADDR
           MOVE HV-CUST-PHONE   TO VSAM-CUST-PHONE
           MOVE HV-CUST-EMAIL   TO VSAM-CUST-EMAIL
           MOVE HV-CUST-STATUS  TO VSAM-CUST-STATUS
           MOVE HV-CUST-BALANCE TO VSAM-CUST-BALANCE
           MOVE HV-CUST-DATE    TO VSAM-CUST-DATE
           
           REWRITE VSAM-CUST-REC
           .
           
       2500-WRITE-ERROR.
      *****************************************************************
      *    WRITE ERROR RECORD                                          *
      *****************************************************************
           PERFORM 1200-GET-TIMESTAMP
           MOVE WS-CURRENT-TIMESTAMP TO ERR-TIMESTAMP
           MOVE HV-CUST-ID TO ERR-CUST-ID
           
           WRITE ERROR-REC
           ADD 1 TO WS-ERROR-CNT
           .
           
       3000-TERMINATE.
      *****************************************************************
      *    TERMINATION ROUTINE                                         *
      *****************************************************************
           MOVE '3000-TERMINATE' TO WS-ERR-PARAGRAPH
           
           PERFORM 3100-CLOSE-DB2-CURSOR
           PERFORM 3200-LOG-STATS
           PERFORM 3300-CLOSE-FILES
           .
           
       3100-CLOSE-DB2-CURSOR.
      *****************************************************************
      *    CLOSE DB2 CURSOR                                            *
      *****************************************************************
           EXEC SQL CLOSE CUST_CURSOR END-EXEC
           .
           
       3200-LOG-STATS.
      *****************************************************************
      *    LOG PROCESSING STATISTICS                                   *
      *****************************************************************
           PERFORM 1200-GET-TIMESTAMP
           
           MOVE 'INFO ' TO LOG-LEVEL
           STRING 'RECORDS READ     : ' WS-READ-CNT
                  DELIMITED BY SIZE
                  INTO LOG-MESSAGE
           PERFORM 9100-WRITE-LOG
           
           STRING 'RECORDS WRITTEN  : ' WS-WRITE-CNT
                  DELIMITED BY SIZE
                  INTO LOG-MESSAGE
           PERFORM 9100-WRITE-LOG
           
           STRING 'RECORDS IN ERROR : ' WS-ERROR-CNT
                  DELIMITED BY SIZE
                  INTO LOG-MESSAGE
           PERFORM 9100-WRITE-LOG
           
           STRING 'VSAM UPDATES     : ' WS-VSAM-CNT
                  DELIMITED BY SIZE
                  INTO LOG-MESSAGE
           PERFORM 9100-WRITE-LOG
           
           STRING 'PROCESSING COMPLETED AT ' WS-CURRENT-TIMESTAMP
                  DELIMITED BY SIZE
                  INTO LOG-MESSAGE
           PERFORM 9100-WRITE-LOG
           .
           
       3300-CLOSE-FILES.
      *****************************************************************
      *    CLOSE ALL FILES                                             *
      *****************************************************************
           CLOSE CUST-OUTPUT-FILE
           CLOSE ERROR-FILE
           CLOSE LOG-FILE
           CLOSE VSAM-CUST-FILE
           .
           
       9100-WRITE-LOG.
      *****************************************************************
      *    WRITE LOG RECORD                                            *
      *****************************************************************
           PERFORM 1200-GET-TIMESTAMP
           MOVE WS-CURRENT-TIMESTAMP TO LOG-TIMESTAMP
           WRITE LOG-REC
           .
