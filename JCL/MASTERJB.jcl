//MASTERJB JOB (ACCT001),'MAINFRAME DEMO',
//             CLASS=A,MSGCLASS=X,MSGLEVEL=(1,1),
//             NOTIFY=&SYSUID,TIME=(,30),REGION=0M
//*********************************************************************
//*  MASTER JCL - COMPREHENSIVE MAINFRAME DEMONSTRATION               *
//*  THIS JOB DEMONSTRATES ALL MAINFRAME TECHNOLOGIES                 *
//*  INCLUDING: JCL, COBOL, DB2, CICS, IMS, VSAM, AND MORE           *
//*********************************************************************
//*
//         SET HLQ=PROD.MAINFRM
//         SET ENV=PROD
//         SET LOGDSN=&HLQ..LOGS.D&LYYMMDD
//         SET RUNDATE=&LYYMMDD
//*
//*-------------------------------------------------------------------*
//*  STEP 1: INITIALIZE LOGGING DATASET                               *
//*-------------------------------------------------------------------*
//INITLOG  EXEC PGM=IEFBR14
//LOGFILE  DD  DSN=&LOGDSN,
//             DISP=(NEW,CATLG,DELETE),
//             SPACE=(CYL,(10,5),RLSE),
//             DCB=(RECFM=FB,LRECL=133,BLKSIZE=0)
//*
//*-------------------------------------------------------------------*
//*  STEP 2: WRITE JOB START LOG ENTRY                                *
//*-------------------------------------------------------------------*
//LOGSTART EXEC LOGPROC,
//         LOGMSG='JOB STARTED - MASTER BATCH PROCESSING'
//*
//*-------------------------------------------------------------------*
//*  STEP 3: EXECUTE DB2 EXTRACTION VIA COBOL PROGRAM                 *
//*-------------------------------------------------------------------*
//DB2EXTR  EXEC DSNCOBOL,
//         PROG=CUSTEXTR,
//         PLAN=CUSTPLAN,
//         LIB='&HLQ..LOADLIB'
//STEPLIB  DD  DSN=&HLQ..LOADLIB,DISP=SHR
//         DD  DSN=DB2.V12.SDSNLOAD,DISP=SHR
//SYSPRINT DD  SYSOUT=*
//SYSOUT   DD  SYSOUT=*
//CUSTFILE DD  DSN=&HLQ..CUSTOMER.EXTRACT,
//             DISP=(NEW,CATLG,DELETE),
//             SPACE=(CYL,(50,10),RLSE),
//             DCB=(RECFM=FB,LRECL=500,BLKSIZE=0)
//ERRFILE  DD  DSN=&HLQ..CUSTOMER.ERRORS,
//             DISP=(NEW,CATLG,DELETE),
//             SPACE=(CYL,(5,2),RLSE),
//             DCB=(RECFM=FB,LRECL=200,BLKSIZE=0)
//LOGDD    DD  DSN=&LOGDSN,DISP=MOD
//*
//*-------------------------------------------------------------------*
//*  STEP 4: PROCESS VSAM CUSTOMER FILE                               *
//*-------------------------------------------------------------------*
//VSAMPROC EXEC VSAMPROC,
//         VSAMFILE='&HLQ..VSAM.CUSTMAST'
//*
//*-------------------------------------------------------------------*
//*  STEP 5: CALL IMS DB TRANSACTION                                  *
//*-------------------------------------------------------------------*
//IMSDB    EXEC IMSPROC,
//         PSB=CUSTPSB,
//         DBD=CUSTDBD
//*
//*-------------------------------------------------------------------*
//*  STEP 6: GENERATE REPORTS USING SAS                               *
//*-------------------------------------------------------------------*
//SASRPT   EXEC SASPROC,
//         SASPROG=CUSTRPT
//*
//*-------------------------------------------------------------------*
//*  STEP 7: RUN PL/I DATA TRANSFORMATION                             *
//*-------------------------------------------------------------------*
//PLITRANS EXEC PLIPROC,
//         PROG=DATATRAN
//*
//*-------------------------------------------------------------------*
//*  STEP 8: EXECUTE FOCUS REPORT                                     *
//*-------------------------------------------------------------------*
//FOCUSRP  EXEC FOCPROC,
//         FOCPROG=SALESRPT
//*
//*-------------------------------------------------------------------*
//*  STEP 9: RUN REXX FOR DYNAMIC PROCESSING                          *
//*-------------------------------------------------------------------*
//REXXEXEC EXEC PGM=IRXJCL,PARM='MAINEXEC'
//SYSEXEC  DD  DSN=&HLQ..REXX.EXEC,DISP=SHR
//SYSTSPRT DD  SYSOUT=*
//SYSTSIN  DD  DUMMY
//INFILE   DD  DSN=&HLQ..CUSTOMER.EXTRACT,DISP=SHR
//OUTFILE  DD  DSN=&HLQ..CUSTOMER.PROCESSED,
//             DISP=(NEW,CATLG,DELETE),
//             SPACE=(CYL,(10,5),RLSE)
//LOGDD    DD  DSN=&LOGDSN,DISP=MOD
//*
//*-------------------------------------------------------------------*
//*  STEP 10: SORT AND MERGE CUSTOMER DATA                            *
//*-------------------------------------------------------------------*
//SORTMRG  EXEC PGM=SORT,REGION=128M
//SYSOUT   DD  SYSOUT=*
//SORTIN   DD  DSN=&HLQ..CUSTOMER.PROCESSED,DISP=SHR
//SORTOUT  DD  DSN=&HLQ..CUSTOMER.SORTED,
//             DISP=(NEW,CATLG,DELETE),
//             SPACE=(CYL,(20,5),RLSE),
//             DCB=(RECFM=FB,LRECL=500,BLKSIZE=0)
//SYSIN    DD  *
  SORT FIELDS=(1,10,CH,A)
  SUM FIELDS=NONE
/*
//*
//*-------------------------------------------------------------------*
//*  STEP 11: TRANSMIT DATA VIA CONNECT:DIRECT                        *
//*-------------------------------------------------------------------*
//CDTRANS  EXEC CDPROC,
//         PROCESS=CUSTXMIT
//*
//*-------------------------------------------------------------------*
//*  STEP 12: FTP FILES TO EXTERNAL SYSTEM                            *
//*-------------------------------------------------------------------*
//FTPSTEP  EXEC FTPPROC,
//         SCRIPT=CUSTFTP
//*
//*-------------------------------------------------------------------*
//*  STEP 13: ARCHIVE PROCESSED DATA                                  *
//*-------------------------------------------------------------------*
//ARCHIVE  EXEC PGM=IEBGENER
//SYSPRINT DD  SYSOUT=*
//SYSUT1   DD  DSN=&HLQ..CUSTOMER.SORTED,DISP=SHR
//SYSUT2   DD  DSN=&HLQ..ARCHIVE.CUST.D&RUNDATE,
//             DISP=(NEW,CATLG,DELETE),
//             SPACE=(CYL,(50,10),RLSE),
//             DCB=(RECFM=FB,LRECL=500,BLKSIZE=0)
//SYSIN    DD  DUMMY
//*
//*-------------------------------------------------------------------*
//*  STEP 14: CLEANUP AND LOG JOB COMPLETION                          *
//*-------------------------------------------------------------------*
//LOGEND   EXEC LOGPROC,
//         LOGMSG='JOB COMPLETED SUCCESSFULLY'
//*
//*-------------------------------------------------------------------*
//*  ABEND HANDLER - CATCHES ANY STEP FAILURES                        *
//*-------------------------------------------------------------------*
//ABENDCHK EXEC ABENDPRC,COND=(0,NE)
//*
