      *****************************************************************
      *  CUSTMAP - CICS MAP SYMBOLIC COPYBOOK                          *
      *  GENERATED FROM BMS MAPSET CUSTMAPS                            *
      *  VERSION: 1.0                                                  *
      *****************************************************************
      *
      *    SYMBOLIC MAP INPUT AREA
       01  CUSTMAPI.
           05  FILLER               PIC X(12).
      *    CUSTOMER ID FIELD
           05  CUSTIDL              PIC S9(04) COMP.
           05  CUSTIDF              PIC X(01).
           05  FILLER REDEFINES CUSTIDF.
               10  CUSTIDA          PIC X(01).
           05  CUSTIDI              PIC X(10).
      *    CUSTOMER NAME FIELD
           05  CUSTNAMEL            PIC S9(04) COMP.
           05  CUSTNAMEF            PIC X(01).
           05  FILLER REDEFINES CUSTNAMEF.
               10  CUSTNAMEA        PIC X(01).
           05  CUSTNAMEI            PIC X(50).
      *    CUSTOMER ADDRESS FIELD
           05  CUSTADDRL            PIC S9(04) COMP.
           05  CUSTADDRF            PIC X(01).
           05  FILLER REDEFINES CUSTADDRF.
               10  CUSTADDRA        PIC X(01).
           05  CUSTADDRI            PIC X(60).
      *    CUSTOMER PHONE FIELD
           05  CUSTPHONEL           PIC S9(04) COMP.
           05  CUSTPHONEF           PIC X(01).
           05  FILLER REDEFINES CUSTPHONEF.
               10  CUSTPHONEA       PIC X(01).
           05  CUSTPHONEI           PIC X(15).
      *    CUSTOMER EMAIL FIELD
           05  CUSTEMALL            PIC S9(04) COMP.
           05  CUSTEMALF            PIC X(01).
           05  FILLER REDEFINES CUSTEMALF.
               10  CUSTEMALA        PIC X(01).
           05  CUSTEMALI            PIC X(30).
      *    CUSTOMER STATUS FIELD
           05  CUSTSTATL            PIC S9(04) COMP.
           05  CUSTSTATF            PIC X(01).
           05  FILLER REDEFINES CUSTSTATF.
               10  CUSTSTATA        PIC X(01).
           05  CUSTSTATI            PIC X(01).
      *    CUSTOMER BALANCE FIELD
           05  CUSTBALL             PIC S9(04) COMP.
           05  CUSTBALF             PIC X(01).
           05  FILLER REDEFINES CUSTBALF.
               10  CUSTBALA         PIC X(01).
           05  CUSTBALI             PIC X(14).
      *    ERROR MESSAGE FIELD
           05  ERRMSGL              PIC S9(04) COMP.
           05  ERRMSGF              PIC X(01).
           05  FILLER REDEFINES ERRMSGF.
               10  ERRMSGA          PIC X(01).
           05  ERRMSGI              PIC X(79).
      *
      *    SYMBOLIC MAP OUTPUT AREA
       01  CUSTMAPO REDEFINES CUSTMAPI.
           05  FILLER               PIC X(12).
           05  FILLER               PIC X(03).
           05  CUSTIDO              PIC X(10).
           05  FILLER               PIC X(03).
           05  CUSTNAMEO            PIC X(50).
           05  FILLER               PIC X(03).
           05  CUSTADDRO            PIC X(60).
           05  FILLER               PIC X(03).
           05  CUSTPHONEO           PIC X(15).
           05  FILLER               PIC X(03).
           05  CUSTEMALO            PIC X(30).
           05  FILLER               PIC X(03).
           05  CUSTSTATO            PIC X(01).
           05  FILLER               PIC X(03).
           05  CUSTBALO             PIC X(14).
           05  FILLER               PIC X(03).
           05  ERRMSGO              PIC X(79).
      *
