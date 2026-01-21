//DB2BATCH JOB (ACCT002),'DB2 BATCH PROC',
//             CLASS=A,MSGCLASS=X,MSGLEVEL=(1,1),
//             NOTIFY=&SYSUID,REGION=0M
//*********************************************************************
//*  DB2 BATCH PROCESSING JOB                                          *
//*  DEMONSTRATES DB2 OPERATIONS WITH COBOL                           *
//*********************************************************************
//*
//         SET HLQ=PROD.MAINFRM
//         SET DB2SYS=DB2P
//         SET DB2PLAN=CUSTPLAN
//*
//*-------------------------------------------------------------------*
//*  LOG INITIALIZATION                                                *
//*-------------------------------------------------------------------*
//LOGINIT  EXEC LOGPROC,LOGMSG='DB2 BATCH JOB STARTED'
//*
//*-------------------------------------------------------------------*
//*  STEP 1: BIND DB2 PLAN (IF NEEDED)                                 *
//*-------------------------------------------------------------------*
//BIND     EXEC PGM=IKJEFT01,DYNAMNBR=20
//STEPLIB  DD  DSN=DB2.V12.SDSNLOAD,DISP=SHR
//DBRMLIB  DD  DSN=&HLQ..DBRMLIB,DISP=SHR
//SYSTSPRT DD  SYSOUT=*
//SYSPRINT DD  SYSOUT=*
//SYSUDUMP DD  SYSOUT=*
//SYSTSIN  DD  *
  DSN SYSTEM(&DB2SYS)
  BIND PACKAGE(CUSTPKG) MEMBER(CUSTEXTR) -
       ACTION(REPLACE) VALIDATE(BIND) ISOLATION(CS)
  BIND PLAN(&DB2PLAN) PKLIST(CUSTPKG.*) -
       ACTION(REPLACE) VALIDATE(BIND) ISOLATION(CS)
  END
/*
//*
//*-------------------------------------------------------------------*
//*  STEP 2: EXECUTE DB2 COBOL EXTRACTION PROGRAM                      *
//*-------------------------------------------------------------------*
//EXTRACT  EXEC PGM=IKJEFT01,DYNAMNBR=20
//STEPLIB  DD  DSN=&HLQ..LOADLIB,DISP=SHR
//         DD  DSN=DB2.V12.SDSNLOAD,DISP=SHR
//DBRMLIB  DD  DSN=&HLQ..DBRMLIB,DISP=SHR
//SYSTSPRT DD  SYSOUT=*
//SYSPRINT DD  SYSOUT=*
//SYSOUT   DD  SYSOUT=*
//SYSUDUMP DD  SYSOUT=*
//*
//CUSTOUT  DD  DSN=&HLQ..DB2.CUSTEXTRACT,
//             DISP=(NEW,CATLG,DELETE),
//             SPACE=(CYL,(100,20),RLSE),
//             DCB=(RECFM=FB,LRECL=800,BLKSIZE=0)
//*
//ACCTOUT  DD  DSN=&HLQ..DB2.ACCTEXTRACT,
//             DISP=(NEW,CATLG,DELETE),
//             SPACE=(CYL,(50,10),RLSE),
//             DCB=(RECFM=FB,LRECL=500,BLKSIZE=0)
//*
//ERROUT   DD  DSN=&HLQ..DB2.ERRORS,
//             DISP=(NEW,CATLG,DELETE),
//             SPACE=(CYL,(5,2),RLSE),
//             DCB=(RECFM=FB,LRECL=200,BLKSIZE=0)
//*
//LOGDD    DD  DSN=&HLQ..LOGS.DB2BATCH,DISP=MOD
//*
//SYSTSIN  DD  *
  DSN SYSTEM(&DB2SYS)
  RUN PROGRAM(CUSTEXTR) PLAN(&DB2PLAN) -
      LIB('&HLQ..LOADLIB')
  END
/*
//*
//*-------------------------------------------------------------------*
//*  STEP 3: DB2 STATISTICS UPDATE                                     *
//*-------------------------------------------------------------------*
//RUNSTAT  EXEC PGM=IKJEFT01,DYNAMNBR=20
//STEPLIB  DD  DSN=DB2.V12.SDSNLOAD,DISP=SHR
//SYSTSPRT DD  SYSOUT=*
//SYSPRINT DD  SYSOUT=*
//SYSUDUMP DD  SYSOUT=*
//SYSTSIN  DD  *
  DSN SYSTEM(&DB2SYS)
  RUN PROGRAM(DSNTIAD) PLAN(DSNTIA12) -
      LIB('DB2.V12.RUNLIB.LOAD')
  END
/*
//SYSIN    DD  *
  RUNSTATS TABLESPACE CUSTDB.CUSTTBS
    TABLE(CUSTDB.CUSTOMER)
    INDEX(ALL)
    SHRLEVEL CHANGE
    REPORT YES;
/*
//*
//*-------------------------------------------------------------------*
//*  STEP 4: UNLOAD CUSTOMER TABLE                                     *
//*-------------------------------------------------------------------*
//UNLOAD   EXEC PGM=IKJEFT01,DYNAMNBR=20
//STEPLIB  DD  DSN=DB2.V12.SDSNLOAD,DISP=SHR
//SYSTSPRT DD  SYSOUT=*
//SYSPRINT DD  SYSOUT=*
//SYSUDUMP DD  SYSOUT=*
//SYSREC00 DD  DSN=&HLQ..DB2.UNLOAD.DATA,
//             DISP=(NEW,CATLG,DELETE),
//             SPACE=(CYL,(200,50),RLSE),
//             DCB=(RECFM=FB,LRECL=32760,BLKSIZE=0)
//SYSPUNCH DD  DSN=&HLQ..DB2.UNLOAD.CTL,
//             DISP=(NEW,CATLG,DELETE),
//             SPACE=(TRK,(5,2),RLSE)
//SYSTSIN  DD  *
  DSN SYSTEM(&DB2SYS)
  RUN PROGRAM(DSNTIAUL) PLAN(DSNTIB12) -
      LIB('DB2.V12.RUNLIB.LOAD')
  END
/*
//SYSIN    DD  *
  SELECT * FROM CUSTDB.CUSTOMER
  WHERE CUST_STATUS = 'A'
  ORDER BY CUST_ID;
/*
//*
//*-------------------------------------------------------------------*
//*  LOG JOB COMPLETION                                                *
//*-------------------------------------------------------------------*
//LOGEND   EXEC LOGPROC,LOGMSG='DB2 BATCH JOB COMPLETED'
//*
