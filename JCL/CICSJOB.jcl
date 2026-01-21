//CICSJOB  JOB (ACCT003),'CICS INTERFACE',
//             CLASS=A,MSGCLASS=X,MSGLEVEL=(1,1),
//             NOTIFY=&SYSUID,REGION=0M
//*********************************************************************
//*  CICS BATCH INTERFACE JOB                                         *
//*  DEMONSTRATES CICS TRANSACTION INITIATION FROM BATCH              *
//*********************************************************************
//*
//         SET HLQ=PROD.MAINFRM
//         SET CICSRGN=CICSPROD
//*
//*-------------------------------------------------------------------*
//*  LOG INITIALIZATION                                                *
//*-------------------------------------------------------------------*
//LOGINIT  EXEC LOGPROC,LOGMSG='CICS BATCH INTERFACE STARTED'
//*
//*-------------------------------------------------------------------*
//*  STEP 1: PREPARE CICS TRANSACTION INPUT FILE                       *
//*-------------------------------------------------------------------*
//PREPINP  EXEC PGM=CUSTPREP
//STEPLIB  DD  DSN=&HLQ..LOADLIB,DISP=SHR
//SYSPRINT DD  SYSOUT=*
//INPUTFL  DD  DSN=&HLQ..BATCH.INPUT,DISP=SHR
//CICSINP  DD  DSN=&HLQ..CICS.TRANSINP,
//             DISP=(NEW,CATLG,DELETE),
//             SPACE=(CYL,(10,5),RLSE),
//             DCB=(RECFM=FB,LRECL=100,BLKSIZE=0)
//LOGDD    DD  SYSOUT=*
//*
//*-------------------------------------------------------------------*
//*  STEP 2: START CICS TRANSACTION VIA CICS BATCH INTERFACE           *
//*-------------------------------------------------------------------*
//CICSTRAN EXEC PGM=DFHSIP,REGION=0M
//STEPLIB  DD  DSN=CICS.TS54.CICS.SDFHLOAD,DISP=SHR
//DFHCSD   DD  DSN=&CICSRGN..DFHCSD,DISP=SHR
//DFHTEMP  DD  DSN=&CICSRGN..DFHTEMP,DISP=SHR
//DFHINTRA DD  DSN=&CICSRGN..DFHINTRA,DISP=SHR
//DFHAUXT  DD  SYSOUT=*
//DFHCXRF  DD  SYSOUT=*
//DFHDMPA  DD  SYSOUT=*
//SYSPRINT DD  SYSOUT=*
//SYSOUT   DD  SYSOUT=*
//*
//TRANDATA DD  DSN=&HLQ..CICS.TRANSINP,DISP=SHR
//TRANOUT  DD  DSN=&HLQ..CICS.TRANSOUT,
//             DISP=(NEW,CATLG,DELETE),
//             SPACE=(CYL,(20,5),RLSE),
//             DCB=(RECFM=FB,LRECL=200,BLKSIZE=0)
//LOGDD    DD  DSN=&HLQ..LOGS.CICSBATCH,DISP=MOD
//*
//*-------------------------------------------------------------------*
//*  STEP 3: CICS START TRANSACTION USING CECI                         *
//*-------------------------------------------------------------------*
//STARTTXN EXEC PGM=DFHCEBT,REGION=0M
//STEPLIB  DD  DSN=CICS.TS54.CICS.SDFHLOAD,DISP=SHR
//SYSPRINT DD  SYSOUT=*
//SYSTSPRT DD  SYSOUT=*
//CEBTINPT DD  *
CECI START TRANSID('CUST') FROM('BATCH001') LENGTH(8)
/*
//*
//*-------------------------------------------------------------------*
//*  STEP 4: PROCESS CICS OUTPUT FILE                                  *
//*-------------------------------------------------------------------*
//PROCOUT  EXEC PGM=CICSPROC
//STEPLIB  DD  DSN=&HLQ..LOADLIB,DISP=SHR
//SYSPRINT DD  SYSOUT=*
//CICSIN   DD  DSN=&HLQ..CICS.TRANSOUT,DISP=SHR
//RPTOUT   DD  DSN=&HLQ..CICS.REPORT,
//             DISP=(NEW,CATLG,DELETE),
//             SPACE=(CYL,(5,2),RLSE),
//             DCB=(RECFM=FBA,LRECL=133,BLKSIZE=0)
//LOGDD    DD  DSN=&HLQ..LOGS.CICSBATCH,DISP=MOD
//*
//*-------------------------------------------------------------------*
//*  LOG JOB COMPLETION                                                *
//*-------------------------------------------------------------------*
//LOGEND   EXEC LOGPROC,LOGMSG='CICS BATCH INTERFACE COMPLETED'
//*
