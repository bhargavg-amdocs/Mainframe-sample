      *****************************************************************
      *  CUSTREC - CUSTOMER RECORD COPYBOOK                            *
      *  USED BY: CUSTEXTR, CUSTPROC, CUSTLOAD, CUSTRPT                *
      *  VERSION: 1.0                                                  *
      *****************************************************************
       01  CUSTOMER-RECORD.
           05  CR-CUST-ID           PIC X(10).
           05  CR-CUST-NAME         PIC X(50).
           05  CR-CUST-ADDR.
               10  CR-ADDR-LINE1    PIC X(40).
               10  CR-ADDR-LINE2    PIC X(40).
               10  CR-CITY          PIC X(30).
               10  CR-STATE         PIC X(02).
               10  CR-ZIP           PIC X(10).
               10  CR-COUNTRY       PIC X(20).
           05  CR-CUST-PHONE        PIC X(15).
           05  CR-CUST-EMAIL        PIC X(50).
           05  CR-CUST-STATUS       PIC X(01).
               88  CUST-ACTIVE      VALUE 'A'.
               88  CUST-INACTIVE    VALUE 'I'.
               88  CUST-SUSPENDED   VALUE 'S'.
               88  CUST-CLOSED      VALUE 'C'.
           05  CR-CUST-TYPE         PIC X(02).
               88  CUST-RETAIL      VALUE 'RT'.
               88  CUST-WHOLESALE   VALUE 'WH'.
               88  CUST-CORPORATE   VALUE 'CO'.
           05  CR-CUST-BALANCE      PIC S9(11)V99 COMP-3.
           05  CR-CUST-CREDIT-LIMIT PIC S9(11)V99 COMP-3.
           05  CR-CUST-DATE.
               10  CR-CREATE-DATE   PIC X(10).
               10  CR-UPDATE-DATE   PIC X(10).
               10  CR-LAST-ORDER    PIC X(10).
           05  CR-CUST-FLAGS.
               10  CR-EMAIL-OPT-IN  PIC X(01).
               10  CR-PHONE-OPT-IN  PIC X(01).
               10  CR-MAIL-OPT-IN   PIC X(01).
               10  CR-TAX-EXEMPT    PIC X(01).
           05  CR-CUST-RATING       PIC X(01).
               88  RATING-EXCELLENT VALUE 'A'.
               88  RATING-GOOD      VALUE 'B'.
               88  RATING-AVERAGE   VALUE 'C'.
               88  RATING-POOR      VALUE 'D'.
               88  RATING-WATCH     VALUE 'W'.
           05  CR-SALES-REP-ID      PIC X(10).
           05  CR-REGION-CODE       PIC X(04).
           05  CR-TERRITORY-CODE    PIC X(04).
           05  FILLER               PIC X(87).
      *
      *    RECORD LENGTH: 500 BYTES
      *
