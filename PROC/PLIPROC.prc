//*********************************************************************
//*  PLIPROC - PL/I EXECUTION PROCEDURE                                *
//*  RUNS PL/I PROGRAMS WITH STANDARD DD ALLOCATIONS                   *
//*********************************************************************
//PLIPROC  PROC PROG='PLIPROG',
//         LIB='PROD.MAINFRM.LOADLIB',
//         REGION=0M
//*
//PLISTEP  EXEC PGM=&PROG,REGION=&REGION
//STEPLIB  DD  DSN=&LIB,DISP=SHR
//         DD  DSN=CEE.SCEERUN,DISP=SHR
//         DD  DSN=PLI.V52.SIBMLINK,DISP=SHR
//SYSPRINT DD  SYSOUT=*
//SYSOUT   DD  SYSOUT=*
//SYSUDUMP DD  SYSOUT=*
//CEEDUMP  DD  SYSOUT=*
//*
//         PEND
//*
