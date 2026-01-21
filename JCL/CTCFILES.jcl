//CTCFILES JOB (ACCT),'CTC FILE PROCESSING',
//             CLASS=A,MSGCLASS=X,MSGLEVEL=(1,1),
//             NOTIFY=&SYSUID
//*********************************************************************
//*  CTCFILES - CTC (CHANNEL-TO-CHANNEL) FILE PROCESSING              *
//*  DEMONSTRATES: CTC ADAPTER FILE TRANSFERS                         *
//*********************************************************************
//*
//         SET HLQ=PROD.MAINFRM
//         SET CTCADDR=E00
//*
//*-------------------------------------------------------------------*
//*  STEP 1: INITIALIZE CTC CONNECTION                                *
//*-------------------------------------------------------------------*
//INITCTC  EXEC PGM=CTCINIT
//STEPLIB  DD  DSN=SYS1.LINKLIB,DISP=SHR
//SYSPRINT DD  SYSOUT=*
//CTCDD    DD  UNIT=CTC,VOL=SER=&&TEMP,DISP=(NEW,PASS)
//SYSIN    DD  *
  INIT CHANNEL=&CTCADDR
  MODE=BASIC
  BUFSIZE=32760
/*
//*
//*-------------------------------------------------------------------*
//*  STEP 2: SEND FILE VIA CTC                                        *
//*-------------------------------------------------------------------*
//CTCSEND  EXEC PGM=CTCXFER
//STEPLIB  DD  DSN=SYS1.LINKLIB,DISP=SHR
//SYSPRINT DD  SYSOUT=*
//CTCDD    DD  UNIT=CTC,VOL=SER=&&TEMP,DISP=(OLD,PASS)
//INPUTDD  DD  DSN=&HLQ..CUSTOMER.EXTRACT,DISP=SHR
//LOGDD    DD  DSN=&HLQ..CTC.LOG,DISP=MOD
//SYSIN    DD  *
  TRANSFER TYPE=SEND
  FILE INPUT=INPUTDD
  PARTNER=REMOTE01
  COMPRESS=YES
  CHECKSUM=YES
  RETRIES=3
/*
//*
//*-------------------------------------------------------------------*
//*  STEP 3: RECEIVE FILE VIA CTC                                     *
//*-------------------------------------------------------------------*
//CTCRECV  EXEC PGM=CTCXFER
//STEPLIB  DD  DSN=SYS1.LINKLIB,DISP=SHR
//SYSPRINT DD  SYSOUT=*
//CTCDD    DD  UNIT=CTC,VOL=SER=&&TEMP,DISP=(OLD,PASS)
//OUTPUTDD DD  DSN=&HLQ..CTC.RECEIVED,
//             DISP=(NEW,CATLG,DELETE),
//             SPACE=(CYL,(50,10),RLSE),
//             DCB=(RECFM=FB,LRECL=500,BLKSIZE=0)
//LOGDD    DD  DSN=&HLQ..CTC.LOG,DISP=MOD
//SYSIN    DD  *
  TRANSFER TYPE=RECEIVE
  FILE OUTPUT=OUTPUTDD
  PARTNER=REMOTE01
  VERIFY=YES
/*
//*
//*-------------------------------------------------------------------*
//*  STEP 4: TERMINATE CTC CONNECTION                                 *
//*-------------------------------------------------------------------*
//TERMCTC  EXEC PGM=CTCINIT
//STEPLIB  DD  DSN=SYS1.LINKLIB,DISP=SHR
//SYSPRINT DD  SYSOUT=*
//CTCDD    DD  UNIT=CTC,VOL=SER=&&TEMP,DISP=(OLD,DELETE)
//SYSIN    DD  *
  TERM CHANNEL=&CTCADDR
/*
//*
