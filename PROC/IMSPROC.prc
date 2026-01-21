//*********************************************************************
//*  IMSPROC - IMS DATABASE PROCESSING PROCEDURE                       *
//*  EXECUTES IMS DL/I BATCH PROGRAMS                                  *
//*********************************************************************
//IMSPROC  PROC PSB='PSB',
//         DBD='DBD',
//         PROG='IMSPROG',
//         LIB='PROD.MAINFRM.LOADLIB',
//         IMSHLQ='IMS.V15',
//         IMSID='IMS1'
//*
//IMSSTEP  EXEC PGM=DFSRRC00,
//         PARM='DLI,&PROG,&PSB,,,,,,,,,,Y,N,,,,,,,,,,,,'
//STEPLIB  DD  DSN=&IMSHLQ..SDFSRESL,DISP=SHR
//         DD  DSN=&LIB,DISP=SHR
//IMS      DD  DSN=&IMSHLQ..PSBLIB,DISP=SHR
//         DD  DSN=&IMSHLQ..DBDLIB,DISP=SHR
//DFSRESLB DD  DSN=&IMSHLQ..SDFSRESL,DISP=SHR
//SYSPRINT DD  SYSOUT=*
//SYSUDUMP DD  SYSOUT=*
//IMSLOGR  DD  DUMMY
//IEFRDER  DD  DUMMY
//*
//         PEND
//*
