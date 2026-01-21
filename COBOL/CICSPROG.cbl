       IDENTIFICATION DIVISION.
       PROGRAM-ID. CICSPROG.
       AUTHOR. MAINFRAME-DEMO.
      *****************************************************************
      *  CICS ONLINE TRANSACTION PROGRAM                               *
      *  DEMONSTRATES: CICS API, BMS, LOGGING, ERROR HANDLING          *
      *  HANDLES CUSTOMER INQUIRY AND UPDATE TRANSACTIONS              *
      *****************************************************************
       
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       
       DATA DIVISION.
       
       WORKING-STORAGE SECTION.
       
      *    COPYBOOK INCLUSIONS
           COPY CUSTMAP.
           COPY WSCOPY.
           COPY DFHAID.
           COPY DFHBMSCA.
           
      *    DB2 SQLCA
           EXEC SQL INCLUDE SQLCA END-EXEC.
           
      *    DB2 DCLGEN
           EXEC SQL INCLUDE CUSTDCLG END-EXEC.
       
      *    CICS COMMUNICATION AREA
       01  WS-COMMAREA.
           05  WS-COMM-ACTION       PIC X(01).
               88  ACTION-INQUIRY   VALUE 'I'.
               88  ACTION-UPDATE    VALUE 'U'.
               88  ACTION-ADD       VALUE 'A'.
               88  ACTION-DELETE    VALUE 'D'.
           05  WS-COMM-CUST-ID      PIC X(10).
           05  WS-COMM-MSG          PIC X(79).
           05  WS-COMM-RETURN       PIC X(02).
           
      *    WORKING VARIABLES
       01  WS-VARIABLES.
           05  WS-RESP              PIC S9(08) COMP.
           05  WS-RESP2             PIC S9(08) COMP.
           05  WS-TRANS-ID          PIC X(04).
           05  WS-PROGRAM-ID        PIC X(08).
           05  WS-TERMINAL-ID       PIC X(04).
           05  WS-TASK-NUM          PIC S9(07) COMP-3.
           05  WS-DATE              PIC S9(07) COMP-3.
           05  WS-TIME              PIC S9(07) COMP-3.
           05  WS-TIMESTAMP         PIC X(26).
           
      *    ERROR HANDLING
       01  WS-ERROR-INFO.
           05  WS-ERR-PROGRAM       PIC X(08).
           05  WS-ERR-PARAGRAPH     PIC X(30).
           05  WS-ERR-RESP          PIC 9(08).
           05  WS-ERR-RESP2         PIC 9(08).
           05  WS-ERR-MSG           PIC X(100).
           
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
           
      *    MAP SYMBOLIC STORAGE
       01  CUSTMAPI.
           05  FILLER               PIC X(12).
           05  CUSTIDL              PIC S9(04) COMP.
           05  CUSTIDF              PIC X.
           05  FILLER REDEFINES CUSTIDF.
               10  CUSTIDA          PIC X.
           05  CUSTIDI              PIC X(10).
           05  CUSTNAMEL            PIC S9(04) COMP.
           05  CUSTNAMEF            PIC X.
           05  FILLER REDEFINES CUSTNAMEF.
               10  CUSTNAMEA        PIC X.
           05  CUSTNAMEI            PIC X(50).
           05  CUSTADDRL            PIC S9(04) COMP.
           05  CUSTADDRF            PIC X.
           05  FILLER REDEFINES CUSTADDRF.
               10  CUSTADDRA        PIC X.
           05  CUSTADDRI            PIC X(100).
           05  CUSTPHONEL           PIC S9(04) COMP.
           05  CUSTPHONEF           PIC X.
           05  FILLER REDEFINES CUSTPHONEF.
               10  CUSTPHONEA       PIC X.
           05  CUSTPHONEI           PIC X(15).
           05  CUSTEMALL            PIC S9(04) COMP.
           05  CUSTEMALF            PIC X.
           05  FILLER REDEFINES CUSTEMALF.
               10  CUSTEMALA        PIC X.
           05  CUSTEMALI            PIC X(50).
           05  CUSTSTATL            PIC S9(04) COMP.
           05  CUSTSTATF            PIC X.
           05  FILLER REDEFINES CUSTSTATF.
               10  CUSTSTATA        PIC X.
           05  CUSTSTATI            PIC X(01).
           05  CUSTBALL             PIC S9(04) COMP.
           05  CUSTBALF             PIC X.
           05  FILLER REDEFINES CUSTBALF.
               10  CUSTBALA         PIC X.
           05  CUSTBALI             PIC X(14).
           05  ERRMSGLL             PIC S9(04) COMP.
           05  ERRMSGLF             PIC X.
           05  FILLER REDEFINES ERRMSGLF.
               10  ERRMSGLA         PIC X.
           05  ERRMSGLI             PIC X(79).
           
       01  CUSTMAPO REDEFINES CUSTMAPI.
           05  FILLER               PIC X(12).
           05  FILLER               PIC X(03).
           05  CUSTIDO              PIC X(10).
           05  FILLER               PIC X(03).
           05  CUSTNAMEO            PIC X(50).
           05  FILLER               PIC X(03).
           05  CUSTADDRO            PIC X(100).
           05  FILLER               PIC X(03).
           05  CUSTPHONEO           PIC X(15).
           05  FILLER               PIC X(03).
           05  CUSTEMALO            PIC X(50).
           05  FILLER               PIC X(03).
           05  CUSTSTATO            PIC X(01).
           05  FILLER               PIC X(03).
           05  CUSTBALO             PIC X(14).
           05  FILLER               PIC X(03).
           05  ERRMSGO              PIC X(79).
           
      *    TS QUEUE FOR LOGGING
       01  WS-TSQ-NAME              PIC X(08) VALUE 'CUSTLOG '.
       01  WS-TSQ-DATA.
           05  TSQ-TIMESTAMP        PIC X(26).
           05  TSQ-TRANS-ID         PIC X(04).
           05  TSQ-TERMINAL         PIC X(04).
           05  TSQ-TASK-NUM         PIC 9(07).
           05  TSQ-ACTION           PIC X(10).
           05  TSQ-CUST-ID          PIC X(10).
           05  TSQ-MESSAGE          PIC X(50).
       01  WS-TSQ-LENGTH            PIC S9(04) COMP VALUE 111.
           
       LINKAGE SECTION.
       01  DFHCOMMAREA              PIC X(92).
       
       PROCEDURE DIVISION.
       
       0000-MAIN-PROCESS.
      *****************************************************************
      *    MAIN PROCESSING CONTROL                                     *
      *****************************************************************
           MOVE 'CICSPROG' TO WS-ERR-PROGRAM
           
           PERFORM 1000-INITIALIZE
           
           EVALUATE TRUE
               WHEN EIBCALEN = 0
                   PERFORM 2000-FIRST-TIME
               WHEN EIBAID = DFHPF3
                   PERFORM 9000-RETURN-TO-CICS
               WHEN EIBAID = DFHENTER
                   PERFORM 3000-PROCESS-INPUT
               WHEN EIBAID = DFHPF1
                   PERFORM 4000-INQUIRY
               WHEN EIBAID = DFHPF2
                   PERFORM 5000-UPDATE
               WHEN EIBAID = DFHPF5
                   PERFORM 6000-ADD-CUSTOMER
               WHEN EIBAID = DFHPF12
                   PERFORM 9000-RETURN-TO-CICS
               WHEN OTHER
                   MOVE 'INVALID KEY PRESSED' TO ERRMSGO
                   PERFORM 8000-SEND-MAP
           END-EVALUATE
           
           EXEC CICS RETURN
               TRANSID('CUST')
               COMMAREA(WS-COMMAREA)
               LENGTH(LENGTH OF WS-COMMAREA)
           END-EXEC
           .
           
       1000-INITIALIZE.
      *****************************************************************
      *    INITIALIZATION ROUTINE                                      *
      *****************************************************************
           MOVE EIBTRNID TO WS-TRANS-ID
           MOVE EIBTRMID TO WS-TERMINAL-ID
           MOVE EIBTASKN TO WS-TASK-NUM
           
           IF EIBCALEN > 0
               MOVE DFHCOMMAREA TO WS-COMMAREA
           END-IF
           
           PERFORM 1100-GET-TIMESTAMP
           .
           
       1100-GET-TIMESTAMP.
      *****************************************************************
      *    GET CURRENT TIMESTAMP                                       *
      *****************************************************************
           EXEC CICS ASKTIME
               ABSTIME(WS-TIME)
           END-EXEC
           
           EXEC CICS FORMATTIME
               ABSTIME(WS-TIME)
               YYYYMMDD(WS-DATE)
               TIME(WS-TIMESTAMP)
               DATESEP('/')
               TIMESEP(':')
           END-EXEC
           .
           
       2000-FIRST-TIME.
      *****************************************************************
      *    FIRST TIME ENTRY - DISPLAY EMPTY MAP                        *
      *****************************************************************
           INITIALIZE CUSTMAPO
           MOVE 'ENTER CUSTOMER ID AND PRESS PF1 FOR INQUIRY'
               TO ERRMSGO
           PERFORM 8000-SEND-MAP
           PERFORM 7000-LOG-ACTIVITY
           .
           
       3000-PROCESS-INPUT.
      *****************************************************************
      *    PROCESS ENTER KEY                                           *
      *****************************************************************
           PERFORM 8100-RECEIVE-MAP
           
           IF CUSTIDI = SPACES
               MOVE 'PLEASE ENTER CUSTOMER ID' TO ERRMSGO
               PERFORM 8000-SEND-MAP
           ELSE
               MOVE CUSTIDI TO WS-COMM-CUST-ID
               PERFORM 4000-INQUIRY
           END-IF
           .
           
       4000-INQUIRY.
      *****************************************************************
      *    CUSTOMER INQUIRY PROCESSING                                 *
      *****************************************************************
           MOVE '4000-INQUIRY' TO WS-ERR-PARAGRAPH
           PERFORM 8100-RECEIVE-MAP
           
           IF CUSTIDI = SPACES
               MOVE 'ENTER CUSTOMER ID FOR INQUIRY' TO ERRMSGO
               PERFORM 8000-SEND-MAP
           ELSE
               MOVE CUSTIDI TO HV-CUST-ID
               PERFORM 4100-READ-CUSTOMER
               
               IF WS-RESP = DFHRESP(NORMAL)
                   MOVE HV-CUST-ID      TO CUSTIDO
                   MOVE HV-CUST-NAME    TO CUSTNAMEO
                   MOVE HV-CUST-ADDR    TO CUSTADDRO
                   MOVE HV-CUST-PHONE   TO CUSTPHONEO
                   MOVE HV-CUST-EMAIL   TO CUSTEMALO
                   MOVE HV-CUST-STATUS  TO CUSTSTATO
                   MOVE HV-CUST-BALANCE TO CUSTBALO
                   MOVE 'CUSTOMER FOUND - PF2 TO UPDATE'
                       TO ERRMSGO
                   SET ACTION-INQUIRY TO TRUE
               ELSE
                   MOVE 'CUSTOMER NOT FOUND' TO ERRMSGO
               END-IF
               
               PERFORM 8000-SEND-MAP
               MOVE 'INQUIRY' TO TSQ-ACTION
               MOVE HV-CUST-ID TO TSQ-CUST-ID
               PERFORM 7000-LOG-ACTIVITY
           END-IF
           .
           
       4100-READ-CUSTOMER.
      *****************************************************************
      *    READ CUSTOMER FROM DB2                                      *
      *****************************************************************
           EXEC SQL
               SELECT CUST_ID,
                      CUST_NAME,
                      CUST_ADDR,
                      CUST_PHONE,
                      CUST_EMAIL,
                      CUST_STATUS,
                      CUST_BALANCE
               INTO :HV-CUST-ID,
                    :HV-CUST-NAME,
                    :HV-CUST-ADDR,
                    :HV-CUST-PHONE,
                    :HV-CUST-EMAIL,
                    :HV-CUST-STATUS,
                    :HV-CUST-BALANCE
               FROM CUSTDB.CUSTOMER
               WHERE CUST_ID = :HV-CUST-ID
           END-EXEC
           
           IF SQLCODE = 0
               MOVE DFHRESP(NORMAL) TO WS-RESP
           ELSE
               MOVE DFHRESP(NOTFND) TO WS-RESP
           END-IF
           .
           
       5000-UPDATE.
      *****************************************************************
      *    CUSTOMER UPDATE PROCESSING                                  *
      *****************************************************************
           MOVE '5000-UPDATE' TO WS-ERR-PARAGRAPH
           PERFORM 8100-RECEIVE-MAP
           
           IF CUSTIDI = SPACES
               MOVE 'ENTER CUSTOMER ID FOR UPDATE' TO ERRMSGO
           ELSE
               MOVE CUSTIDI     TO HV-CUST-ID
               MOVE CUSTNAMEI   TO HV-CUST-NAME
               MOVE CUSTADDRI   TO HV-CUST-ADDR
               MOVE CUSTPHONEI  TO HV-CUST-PHONE
               MOVE CUSTEMALI   TO HV-CUST-EMAIL
               MOVE CUSTSTATI   TO HV-CUST-STATUS
               
               PERFORM 5100-UPDATE-CUSTOMER
               
               IF SQLCODE = 0
                   MOVE 'CUSTOMER UPDATED SUCCESSFULLY' TO ERRMSGO
                   EXEC CICS SYNCPOINT END-EXEC
               ELSE
                   STRING 'UPDATE FAILED: SQLCODE=' SQLCODE
                       DELIMITED BY SIZE INTO ERRMSGO
                   EXEC CICS SYNCPOINT ROLLBACK END-EXEC
               END-IF
               
               MOVE 'UPDATE' TO TSQ-ACTION
               MOVE HV-CUST-ID TO TSQ-CUST-ID
               PERFORM 7000-LOG-ACTIVITY
           END-IF
           
           PERFORM 8000-SEND-MAP
           .
           
       5100-UPDATE-CUSTOMER.
      *****************************************************************
      *    UPDATE CUSTOMER IN DB2                                      *
      *****************************************************************
           EXEC SQL
               UPDATE CUSTDB.CUSTOMER
               SET CUST_NAME = :HV-CUST-NAME,
                   CUST_ADDR = :HV-CUST-ADDR,
                   CUST_PHONE = :HV-CUST-PHONE,
                   CUST_EMAIL = :HV-CUST-EMAIL,
                   CUST_STATUS = :HV-CUST-STATUS,
                   LAST_UPDATE = CURRENT TIMESTAMP
               WHERE CUST_ID = :HV-CUST-ID
           END-EXEC
           .
           
       6000-ADD-CUSTOMER.
      *****************************************************************
      *    ADD NEW CUSTOMER                                            *
      *****************************************************************
           MOVE '6000-ADD-CUSTOMER' TO WS-ERR-PARAGRAPH
           PERFORM 8100-RECEIVE-MAP
           
           IF CUSTIDI = SPACES
               MOVE 'ENTER CUSTOMER ID FOR NEW CUSTOMER' TO ERRMSGO
           ELSE
               MOVE CUSTIDI     TO HV-CUST-ID
               MOVE CUSTNAMEI   TO HV-CUST-NAME
               MOVE CUSTADDRI   TO HV-CUST-ADDR
               MOVE CUSTPHONEI  TO HV-CUST-PHONE
               MOVE CUSTEMALI   TO HV-CUST-EMAIL
               MOVE CUSTSTATI   TO HV-CUST-STATUS
               MOVE 0           TO HV-CUST-BALANCE
               
               PERFORM 6100-INSERT-CUSTOMER
               
               IF SQLCODE = 0
                   MOVE 'CUSTOMER ADDED SUCCESSFULLY' TO ERRMSGO
                   EXEC CICS SYNCPOINT END-EXEC
               ELSE
                   STRING 'INSERT FAILED: SQLCODE=' SQLCODE
                       DELIMITED BY SIZE INTO ERRMSGO
                   EXEC CICS SYNCPOINT ROLLBACK END-EXEC
               END-IF
               
               MOVE 'ADD' TO TSQ-ACTION
               MOVE HV-CUST-ID TO TSQ-CUST-ID
               PERFORM 7000-LOG-ACTIVITY
           END-IF
           
           PERFORM 8000-SEND-MAP
           .
           
       6100-INSERT-CUSTOMER.
      *****************************************************************
      *    INSERT CUSTOMER INTO DB2                                    *
      *****************************************************************
           EXEC SQL
               INSERT INTO CUSTDB.CUSTOMER
               (CUST_ID, CUST_NAME, CUST_ADDR, CUST_PHONE,
                CUST_EMAIL, CUST_STATUS, CUST_BALANCE, CREATED_DATE)
               VALUES
               (:HV-CUST-ID, :HV-CUST-NAME, :HV-CUST-ADDR,
                :HV-CUST-PHONE, :HV-CUST-EMAIL, :HV-CUST-STATUS,
                :HV-CUST-BALANCE, CURRENT TIMESTAMP)
           END-EXEC
           .
           
       7000-LOG-ACTIVITY.
      *****************************************************************
      *    LOG ACTIVITY TO TS QUEUE                                    *
      *****************************************************************
           PERFORM 1100-GET-TIMESTAMP
           MOVE WS-TIMESTAMP TO TSQ-TIMESTAMP
           MOVE WS-TRANS-ID TO TSQ-TRANS-ID
           MOVE WS-TERMINAL-ID TO TSQ-TERMINAL
           MOVE WS-TASK-NUM TO TSQ-TASK-NUM
           
           EXEC CICS WRITEQ TS
               QUEUE(WS-TSQ-NAME)
               FROM(WS-TSQ-DATA)
               LENGTH(WS-TSQ-LENGTH)
               RESP(WS-RESP)
           END-EXEC
           .
           
       8000-SEND-MAP.
      *****************************************************************
      *    SEND MAP TO TERMINAL                                        *
      *****************************************************************
           EXEC CICS SEND
               MAP('CUSTMAP')
               MAPSET('CUSTMAPS')
               FROM(CUSTMAPO)
               ERASE
               RESP(WS-RESP)
           END-EXEC
           .
           
       8100-RECEIVE-MAP.
      *****************************************************************
      *    RECEIVE MAP FROM TERMINAL                                   *
      *****************************************************************
           EXEC CICS RECEIVE
               MAP('CUSTMAP')
               MAPSET('CUSTMAPS')
               INTO(CUSTMAPI)
               RESP(WS-RESP)
           END-EXEC
           
           IF WS-RESP NOT = DFHRESP(NORMAL)
               INITIALIZE CUSTMAPI
           END-IF
           .
           
       9000-RETURN-TO-CICS.
      *****************************************************************
      *    RETURN TO CICS                                              *
      *****************************************************************
           EXEC CICS SEND TEXT
               FROM('TRANSACTION ENDED')
               ERASE
           END-EXEC
           
           EXEC CICS RETURN
           END-EXEC
           .
