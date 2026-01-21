//SN01UTIL JOB (ACCT),'SN01 EXTERNAL UTIL',
//             CLASS=A,MSGCLASS=X,MSGLEVEL=(1,1),
//             NOTIFY=&SYSUID
//*********************************************************************
//*  SN01UTIL - EXTERNAL SN01* UTILITY EXAMPLES                       *
//*  DEMONSTRATES: EXTERNAL UTILITY INVOCATION                        *
//*********************************************************************
//*
//         SET HLQ=PROD.MAINFRM
//*
//*-------------------------------------------------------------------*
//*  SN01SORT - EXTERNAL SORT UTILITY                                 *
//*-------------------------------------------------------------------*
//SN01SORT EXEC PGM=SN01SORT,REGION=0M
//STEPLIB  DD  DSN=VENDOR.SN01.LOADLIB,DISP=SHR
//SYSPRINT DD  SYSOUT=*
//SYSOUT   DD  SYSOUT=*
//SORTIN   DD  DSN=&HLQ..CUSTOMER.EXTRACT,DISP=SHR
//SORTOUT  DD  DSN=&HLQ..CUSTOMER.SORTED,
//             DISP=(NEW,CATLG,DELETE),
//             SPACE=(CYL,(50,10),RLSE),
//             DCB=(RECFM=FB,LRECL=500,BLKSIZE=0)
//SYSIN    DD  *
  SORT FIELDS=(1,10,CH,A)
  SUM FIELDS=NONE
  OPTION DYNALLOC
/*
//*
//*-------------------------------------------------------------------*
//*  SN01COPY - EXTERNAL COPY UTILITY                                 *
//*-------------------------------------------------------------------*
//SN01COPY EXEC PGM=SN01COPY,REGION=0M
//STEPLIB  DD  DSN=VENDOR.SN01.LOADLIB,DISP=SHR
//SYSPRINT DD  SYSOUT=*
//INPUT    DD  DSN=&HLQ..CUSTOMER.SORTED,DISP=SHR
//OUTPUT   DD  DSN=&HLQ..CUSTOMER.ARCHIVE,
//             DISP=(NEW,CATLG,DELETE),
//             SPACE=(CYL,(100,20),RLSE),
//             DCB=(RECFM=FB,LRECL=500,BLKSIZE=0)
//SYSIN    DD  *
  COPY COMPRESS=YES
  RECORD SELECT(CUST_STATUS='A')
/*
//*
//*-------------------------------------------------------------------*
//*  SN01COMP - EXTERNAL FILE COMPARE UTILITY                         *
//*-------------------------------------------------------------------*
//SN01COMP EXEC PGM=SN01COMP,REGION=0M
//STEPLIB  DD  DSN=VENDOR.SN01.LOADLIB,DISP=SHR
//SYSPRINT DD  SYSOUT=*
//FILE1    DD  DSN=&HLQ..CUSTOMER.MASTER.OLD,DISP=SHR
//FILE2    DD  DSN=&HLQ..CUSTOMER.MASTER,DISP=SHR
//DIFFOUT  DD  DSN=&HLQ..CUSTOMER.DIFF,
//             DISP=(NEW,CATLG,DELETE),
//             SPACE=(CYL,(10,5),RLSE)
//SYSIN    DD  *
  COMPARE KEY=(1,10)
  REPORT DIFFERENCES
/*
//*
//*-------------------------------------------------------------------*
//*  SN01XMIT - EXTERNAL TRANSMISSION UTILITY                         *
//*-------------------------------------------------------------------*
//SN01XMIT EXEC PGM=SN01XMIT,REGION=0M
//STEPLIB  DD  DSN=VENDOR.SN01.LOADLIB,DISP=SHR
//SYSPRINT DD  SYSOUT=*
//INPUT    DD  DSN=&HLQ..CUSTOMER.ARCHIVE,DISP=SHR
//NETLOG   DD  DSN=&HLQ..XMIT.LOG,DISP=MOD
//SYSIN    DD  *
  XMIT TO=PARTNER.NODE
  COMPRESS=YES
  ENCRYPT=AES256
  VERIFY=CHECKSUM
/*
//*
