      *****************************************************************
      *  SQLCOPY - SQL/DB2 COMMON COPYBOOK                             *
      *  CONTAINS DB2 RELATED VARIABLES AND CONSTANTS                  *
      *  VERSION: 1.0                                                  *
      *****************************************************************
      *
      *    DB2 COMMON HOST VARIABLES
       01  SQL-HOST-VARIABLES.
           05  SQL-HV-INTEGER      PIC S9(09) COMP.
           05  SQL-HV-SMALLINT     PIC S9(04) COMP.
           05  SQL-HV-DECIMAL      PIC S9(15)V99 COMP-3.
           05  SQL-HV-CHAR10       PIC X(10).
           05  SQL-HV-CHAR30       PIC X(30).
           05  SQL-HV-CHAR50       PIC X(50).
           05  SQL-HV-CHAR100      PIC X(100).
           05  SQL-HV-VARCHAR.
               10  SQL-HV-VC-LEN   PIC S9(04) COMP.
               10  SQL-HV-VC-DATA  PIC X(4096).
           05  SQL-HV-DATE         PIC X(10).
           05  SQL-HV-TIME         PIC X(08).
           05  SQL-HV-TIMESTAMP    PIC X(26).
      *
      *    NULL INDICATORS
       01  SQL-NULL-INDICATORS.
           05  SQL-NI-TABLE OCCURS 50 TIMES
                            PIC S9(04) COMP.
           05  SQL-NI-SINGLE       PIC S9(04) COMP.
      *
      *    SQLCODE CONSTANTS
       01  SQL-RETURN-CODES.
           05  SQL-RC-OK           PIC S9(09) COMP VALUE 0.
           05  SQL-RC-NOT-FOUND    PIC S9(09) COMP VALUE 100.
           05  SQL-RC-DUPLICATE    PIC S9(09) COMP VALUE -803.
           05  SQL-RC-DEADLOCK     PIC S9(09) COMP VALUE -911.
           05  SQL-RC-TIMEOUT      PIC S9(09) COMP VALUE -913.
           05  SQL-RC-ROLLBACK     PIC S9(09) COMP VALUE -914.
      *
      *    DB2 WORK AREAS
       01  SQL-WORK-AREAS.
           05  SQL-WORK-SQLCODE    PIC S9(09).
           05  SQL-WORK-SQLSTATE   PIC X(05).
           05  SQL-WORK-SQLERRM    PIC X(70).
           05  SQL-WORK-ROW-COUNT  PIC S9(09) COMP.
           05  SQL-WORK-COMMIT-CT  PIC S9(09) COMP VALUE 0.
           05  SQL-WORK-FETCH-CT   PIC S9(09) COMP VALUE 0.
      *
      *    DB2 TABLE NAMES
       01  SQL-TABLE-NAMES.
           05  SQL-TBL-CUSTOMER    PIC X(30) VALUE 
               'CUSTDB.CUSTOMER'.
           05  SQL-TBL-ACCOUNT     PIC X(30) VALUE 
               'CUSTDB.ACCOUNT'.
           05  SQL-TBL-TRANS       PIC X(30) VALUE 
               'CUSTDB.TRANSACTION'.
           05  SQL-TBL-PRODUCT     PIC X(30) VALUE 
               'PRODDB.PRODUCT'.
           05  SQL-TBL-ORDER       PIC X(30) VALUE 
               'ORDERDB.ORDER_HDR'.
      *
