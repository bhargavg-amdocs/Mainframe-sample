//VSAMJOB  JOB (ACCT005),'VSAM OPERATIONS',
//             CLASS=A,MSGCLASS=X,MSGLEVEL=(1,1),
//             NOTIFY=&SYSUID,REGION=0M
//*********************************************************************
//*  VSAM FILE OPERATIONS JOB                                          *
//*  DEMONSTRATES VSAM KSDS, ESDS, RRDS, AND LDS OPERATIONS           *
//*********************************************************************
//*
//         SET HLQ=PROD.MAINFRM
//*
//*-------------------------------------------------------------------*
//*  LOG INITIALIZATION                                                *
//*-------------------------------------------------------------------*
//LOGINIT  EXEC LOGPROC,LOGMSG='VSAM OPERATIONS JOB STARTED'
//*
//*-------------------------------------------------------------------*
//*  STEP 1: DELETE EXISTING VSAM CLUSTERS                             *
//*-------------------------------------------------------------------*
//DELETE   EXEC PGM=IDCAMS
//SYSPRINT DD  SYSOUT=*
//SYSIN    DD  *
  DELETE &HLQ..VSAM.CUSTOMER.KSDS CLUSTER PURGE
  SET MAXCC=0
  DELETE &HLQ..VSAM.TRANS.ESDS CLUSTER PURGE
  SET MAXCC=0
  DELETE &HLQ..VSAM.LOOKUP.RRDS CLUSTER PURGE
  SET MAXCC=0
  DELETE &HLQ..VSAM.BINARY.LDS CLUSTER PURGE
  SET MAXCC=0
/*
//*
//*-------------------------------------------------------------------*
//*  STEP 2: DEFINE VSAM KSDS (KEY SEQUENCED DATA SET)                 *
//*-------------------------------------------------------------------*
//DEFKSDS  EXEC PGM=IDCAMS
//SYSPRINT DD  SYSOUT=*
//SYSIN    DD  *
  DEFINE CLUSTER (                                     -
           NAME(&HLQ..VSAM.CUSTOMER.KSDS)              -
           INDEXED                                      -
           KEYS(10 0)                                   -
           RECORDSIZE(500 500)                          -
           SHAREOPTIONS(2 3)                            -
           CYLINDERS(50 10)                             -
           FREESPACE(20 10)                             -
           SPEED                                        -
         )                                             -
         DATA (                                        -
           NAME(&HLQ..VSAM.CUSTOMER.KSDS.DATA)         -
           CONTROLINTERVALSIZE(4096)                    -
         )                                             -
         INDEX (                                       -
           NAME(&HLQ..VSAM.CUSTOMER.KSDS.INDEX)        -
           CONTROLINTERVALSIZE(2048)                    -
         )
/*
//*
//*-------------------------------------------------------------------*
//*  STEP 3: DEFINE VSAM ESDS (ENTRY SEQUENCED DATA SET)               *
//*-------------------------------------------------------------------*
//DEFESDS  EXEC PGM=IDCAMS
//SYSPRINT DD  SYSOUT=*
//SYSIN    DD  *
  DEFINE CLUSTER (                                     -
           NAME(&HLQ..VSAM.TRANS.ESDS)                 -
           NONINDEXED                                   -
           RECORDSIZE(200 500)                          -
           SHAREOPTIONS(2 3)                            -
           CYLINDERS(100 20)                            -
           SPEED                                        -
         )                                             -
         DATA (                                        -
           NAME(&HLQ..VSAM.TRANS.ESDS.DATA)            -
           CONTROLINTERVALSIZE(8192)                    -
         )
/*
//*
//*-------------------------------------------------------------------*
//*  STEP 4: DEFINE VSAM RRDS (RELATIVE RECORD DATA SET)               *
//*-------------------------------------------------------------------*
//DEFRRDS  EXEC PGM=IDCAMS
//SYSPRINT DD  SYSOUT=*
//SYSIN    DD  *
  DEFINE CLUSTER (                                     -
           NAME(&HLQ..VSAM.LOOKUP.RRDS)                -
           NUMBERED                                     -
           RECORDSIZE(100 100)                          -
           SHAREOPTIONS(2 3)                            -
           CYLINDERS(10 5)                              -
         )                                             -
         DATA (                                        -
           NAME(&HLQ..VSAM.LOOKUP.RRDS.DATA)           -
           CONTROLINTERVALSIZE(4096)                    -
         )
/*
//*
//*-------------------------------------------------------------------*
//*  STEP 5: DEFINE VSAM LDS (LINEAR DATA SET)                         *
//*-------------------------------------------------------------------*
//DEFLDS   EXEC PGM=IDCAMS
//SYSPRINT DD  SYSOUT=*
//SYSIN    DD  *
  DEFINE CLUSTER (                                     -
           NAME(&HLQ..VSAM.BINARY.LDS)                 -
           LINEAR                                       -
           SHAREOPTIONS(2 3)                            -
           CYLINDERS(20 5)                              -
         )                                             -
         DATA (                                        -
           NAME(&HLQ..VSAM.BINARY.LDS.DATA)            -
         )
/*
//*
//*-------------------------------------------------------------------*
//*  STEP 6: LOAD VSAM KSDS FROM SEQUENTIAL FILE                       *
//*-------------------------------------------------------------------*
//LOADKSDS EXEC PGM=IDCAMS
//SYSPRINT DD  SYSOUT=*
//INFILE   DD  DSN=&HLQ..CUSTOMER.SEQFILE,DISP=SHR
//OUTFILE  DD  DSN=&HLQ..VSAM.CUSTOMER.KSDS,DISP=SHR
//SYSIN    DD  *
  REPRO INFILE(INFILE) OUTFILE(OUTFILE)
/*
//*
//*-------------------------------------------------------------------*
//*  STEP 7: PROCESS VSAM FILES WITH COBOL PROGRAM                     *
//*-------------------------------------------------------------------*
//VSAMPROC EXEC PGM=VSAMPROC
//STEPLIB  DD  DSN=&HLQ..LOADLIB,DISP=SHR
//SYSPRINT DD  SYSOUT=*
//CUSTVSAM DD  DSN=&HLQ..VSAM.CUSTOMER.KSDS,DISP=SHR
//TRANSVSM DD  DSN=&HLQ..VSAM.TRANS.ESDS,DISP=SHR
//RPTOUT   DD  DSN=&HLQ..VSAM.REPORT,
//             DISP=(NEW,CATLG,DELETE),
//             SPACE=(CYL,(10,5),RLSE),
//             DCB=(RECFM=FBA,LRECL=133,BLKSIZE=0)
//LOGDD    DD  DSN=&HLQ..LOGS.VSAMJOB,DISP=MOD
//*
//*-------------------------------------------------------------------*
//*  STEP 8: BUILD ALTERNATE INDEX                                     *
//*-------------------------------------------------------------------*
//BLDAIX   EXEC PGM=IDCAMS
//SYSPRINT DD  SYSOUT=*
//SYSIN    DD  *
  DELETE &HLQ..VSAM.CUSTOMER.AIX CLUSTER PURGE
  SET MAXCC=0
  DEFINE AIX (                                         -
           NAME(&HLQ..VSAM.CUSTOMER.AIX)               -
           RELATE(&HLQ..VSAM.CUSTOMER.KSDS)            -
           KEYS(30 50)                                  -
           RECORDSIZE(60 60)                            -
           UNIQUEKEY                                    -
           UPGRADE                                      -
           CYLINDERS(5 2)                               -
         )                                             -
         DATA (                                        -
           NAME(&HLQ..VSAM.CUSTOMER.AIX.DATA)          -
         )                                             -
         INDEX (                                       -
           NAME(&HLQ..VSAM.CUSTOMER.AIX.INDEX)         -
         )
  BLDINDEX INDATASET(&HLQ..VSAM.CUSTOMER.KSDS)         -
           OUTDATASET(&HLQ..VSAM.CUSTOMER.AIX)
  DEFINE PATH (                                        -
           NAME(&HLQ..VSAM.CUSTOMER.PATH)              -
           PATHENTRY(&HLQ..VSAM.CUSTOMER.AIX)          -
         )
/*
//*
//*-------------------------------------------------------------------*
//*  STEP 9: PRINT VSAM STATISTICS                                     *
//*-------------------------------------------------------------------*
//LISTCAT  EXEC PGM=IDCAMS
//SYSPRINT DD  SYSOUT=*
//SYSIN    DD  *
  LISTCAT ENTRIES(&HLQ..VSAM.CUSTOMER.KSDS) ALL
  LISTCAT ENTRIES(&HLQ..VSAM.TRANS.ESDS) ALL
/*
//*
//*-------------------------------------------------------------------*
//*  LOG JOB COMPLETION                                                *
//*-------------------------------------------------------------------*
//LOGEND   EXEC LOGPROC,LOGMSG='VSAM OPERATIONS JOB COMPLETED'
//*
