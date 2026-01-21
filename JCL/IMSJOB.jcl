//IMSJOB   JOB (ACCT004),'IMS DB/DC DEMO',
//             CLASS=A,MSGCLASS=X,MSGLEVEL=(1,1),
//             NOTIFY=&SYSUID,REGION=0M
//*********************************************************************
//*  IMS DATABASE AND DATA COMMUNICATIONS JOB                         *
//*  DEMONSTRATES IMS DB AND IMS DC OPERATIONS                        *
//*********************************************************************
//*
//         SET HLQ=PROD.MAINFRM
//         SET IMSID=IMS1
//         SET IMSHLQ=IMS.V15
//*
//*-------------------------------------------------------------------*
//*  LOG INITIALIZATION                                                *
//*-------------------------------------------------------------------*
//LOGINIT  EXEC LOGPROC,LOGMSG='IMS BATCH JOB STARTED'
//*
//*-------------------------------------------------------------------*
//*  STEP 1: IMS DATABASE LOAD (INITIAL LOAD)                          *
//*-------------------------------------------------------------------*
//DBLOAD   EXEC PGM=DFSRRC00,
//         PARM='DLI,IMSLOAD,CUSTPSB,,,,,,,,,,Y,N,,,,,,,,,,,,'
//STEPLIB  DD  DSN=&IMSHLQ..SDFSRESL,DISP=SHR
//         DD  DSN=&HLQ..LOADLIB,DISP=SHR
//IMS      DD  DSN=&IMSHLQ..PSBLIB,DISP=SHR
//         DD  DSN=&IMSHLQ..DBDLIB,DISP=SHR
//DFSRESLB DD  DSN=&IMSHLQ..SDFSRESL,DISP=SHR
//SYSPRINT DD  SYSOUT=*
//SYSUDUMP DD  SYSOUT=*
//*
//* IMS DATABASE DATASETS
//CUSTDB   DD  DSN=&HLQ..IMS.CUSTDB,DISP=SHR
//ACCTDB   DD  DSN=&HLQ..IMS.ACCTDB,DISP=SHR
//TRANDB   DD  DSN=&HLQ..IMS.TRANDB,DISP=SHR
//*
//* INPUT DATA FOR LOADING
//CUSTIN   DD  DSN=&HLQ..IMS.LOAD.INPUT,DISP=SHR
//LOGDD    DD  DSN=&HLQ..LOGS.IMSJOB,DISP=MOD
//*
//*-------------------------------------------------------------------*
//*  STEP 2: IMS DATABASE BATCH PROCESSING                             *
//*-------------------------------------------------------------------*
//DBPROC   EXEC PGM=DFSRRC00,
//         PARM='DLI,IMSBATCH,CUSTPSB,,,,,,,,,,Y,N,,,,,,,,,,,,'
//STEPLIB  DD  DSN=&IMSHLQ..SDFSRESL,DISP=SHR
//         DD  DSN=&HLQ..LOADLIB,DISP=SHR
//IMS      DD  DSN=&IMSHLQ..PSBLIB,DISP=SHR
//         DD  DSN=&IMSHLQ..DBDLIB,DISP=SHR
//DFSRESLB DD  DSN=&IMSHLQ..SDFSRESL,DISP=SHR
//SYSPRINT DD  SYSOUT=*
//SYSUDUMP DD  SYSOUT=*
//*
//CUSTDB   DD  DSN=&HLQ..IMS.CUSTDB,DISP=SHR
//ACCTDB   DD  DSN=&HLQ..IMS.ACCTDB,DISP=SHR
//*
//INPUTFL  DD  DSN=&HLQ..IMS.BATCH.INPUT,DISP=SHR
//OUTPUTFL DD  DSN=&HLQ..IMS.BATCH.OUTPUT,
//             DISP=(NEW,CATLG,DELETE),
//             SPACE=(CYL,(50,10),RLSE),
//             DCB=(RECFM=FB,LRECL=500,BLKSIZE=0)
//LOGDD    DD  DSN=&HLQ..LOGS.IMSJOB,DISP=MOD
//*
//*-------------------------------------------------------------------*
//*  STEP 3: IMS DC MESSAGE QUEUE PROCESSING                           *
//*-------------------------------------------------------------------*
//IMSDC    EXEC PGM=DFSRRC00,
//         PARM='BMP,IMSBMP,CUSTPSB,,,&IMSID,,,,,,,Y,N,,,,,,,,,,,,'
//STEPLIB  DD  DSN=&IMSHLQ..SDFSRESL,DISP=SHR
//         DD  DSN=&HLQ..LOADLIB,DISP=SHR
//IMS      DD  DSN=&IMSHLQ..PSBLIB,DISP=SHR
//         DD  DSN=&IMSHLQ..DBDLIB,DISP=SHR
//DFSRESLB DD  DSN=&IMSHLQ..SDFSRESL,DISP=SHR
//SYSPRINT DD  SYSOUT=*
//SYSUDUMP DD  SYSOUT=*
//*
//CUSTDB   DD  DSN=&HLQ..IMS.CUSTDB,DISP=SHR
//*
//MSGINP   DD  DSN=&HLQ..IMS.MSG.INPUT,DISP=SHR
//MSGOUT   DD  DSN=&HLQ..IMS.MSG.OUTPUT,
//             DISP=(NEW,CATLG,DELETE),
//             SPACE=(CYL,(10,5),RLSE),
//             DCB=(RECFM=VB,LRECL=256,BLKSIZE=0)
//LOGDD    DD  DSN=&HLQ..LOGS.IMSJOB,DISP=MOD
//*
//*-------------------------------------------------------------------*
//*  STEP 4: IMS DATABASE REORGANIZATION                               *
//*-------------------------------------------------------------------*
//REORG    EXEC PGM=DFSURGL0
//STEPLIB  DD  DSN=&IMSHLQ..SDFSRESL,DISP=SHR
//SYSPRINT DD  SYSOUT=*
//DFSUINPT DD  DSN=&HLQ..IMS.CUSTDB,DISP=SHR
//DFSUDUMP DD  DSN=&HLQ..IMS.CUSTDB.UNLOAD,
//             DISP=(NEW,CATLG,DELETE),
//             SPACE=(CYL,(100,20),RLSE)
//DFSCTL   DD  *
  UNLOAD DATABASE CUSTDB SEGMENT CUSTSEG
/*
//*
//*-------------------------------------------------------------------*
//*  STEP 5: GENERATE IMS REPORTS                                      *
//*-------------------------------------------------------------------*
//IMSRPT   EXEC PGM=IMSRPT
//STEPLIB  DD  DSN=&HLQ..LOADLIB,DISP=SHR
//SYSPRINT DD  SYSOUT=*
//RPTOUT   DD  DSN=&HLQ..IMS.REPORTS,
//             DISP=(NEW,CATLG,DELETE),
//             SPACE=(CYL,(10,5),RLSE),
//             DCB=(RECFM=FBA,LRECL=133,BLKSIZE=0)
//LOGDD    DD  DSN=&HLQ..LOGS.IMSJOB,DISP=MOD
//*
//*-------------------------------------------------------------------*
//*  LOG JOB COMPLETION                                                *
//*-------------------------------------------------------------------*
//LOGEND   EXEC LOGPROC,LOGMSG='IMS BATCH JOB COMPLETED'
//*
