//*********************************************************************
//*  DSNCOBOL - DB2 COBOL EXECUTION PROCEDURE                          *
//*  RUNS DB2-ENABLED COBOL PROGRAMS WITH PLAN BINDING                 *
//*********************************************************************
//DSNCOBOL PROC PROG='PROGRAM',
//         PLAN='PLAN',
//         LIB='PROD.MAINFRM.LOADLIB',
//         DB2SYS='DB2P',
//         REGION=0M
//*
//RUNPGM   EXEC PGM=IKJEFT01,DYNAMNBR=20,REGION=&REGION
//STEPLIB  DD  DSN=&LIB,DISP=SHR
//         DD  DSN=DB2.V12.SDSNLOAD,DISP=SHR
//DBRMLIB  DD  DSN=PROD.MAINFRM.DBRMLIB,DISP=SHR
//SYSTSPRT DD  SYSOUT=*
//SYSPRINT DD  SYSOUT=*
//SYSOUT   DD  SYSOUT=*
//SYSUDUMP DD  SYSOUT=*
//SYSTSIN  DD  *,SYMBOLS=JCLONLY
  DSN SYSTEM(&DB2SYS)
  RUN PROGRAM(&PROG) PLAN(&PLAN) -
      LIB('&LIB')
  END
/*
//         PEND
//*
