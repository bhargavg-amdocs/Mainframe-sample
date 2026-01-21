//IEBUTIL  JOB (ACCT),'IBM UTILITIES',
//             CLASS=A,MSGCLASS=X,MSGLEVEL=(1,1),
//             NOTIFY=&SYSUID
//*********************************************************************
//*  IEBUTIL - IBM UTILITY EXAMPLES                                   *
//*  DEMONSTRATES: IEBGENER, IEBCOPY, IEBUPDTE, IEFBR14               *
//*********************************************************************
//*
//         SET HLQ=PROD.MAINFRM
//*
//*-------------------------------------------------------------------*
//*  IEFBR14 - CREATE EMPTY DATA SETS                                 *
//*-------------------------------------------------------------------*
//ALLOC    EXEC PGM=IEFBR14
//NEWFILE  DD  DSN=&HLQ..NEWFILE,
//             DISP=(NEW,CATLG,DELETE),
//             SPACE=(CYL,(10,5),RLSE),
//             DCB=(RECFM=FB,LRECL=80,BLKSIZE=0)
//*
//*-------------------------------------------------------------------*
//*  IEBGENER - COPY SEQUENTIAL FILE                                  *
//*-------------------------------------------------------------------*
//COPY     EXEC PGM=IEBGENER
//SYSPRINT DD  SYSOUT=*
//SYSUT1   DD  DSN=&HLQ..SOURCE.FILE,DISP=SHR
//SYSUT2   DD  DSN=&HLQ..TARGET.FILE,
//             DISP=(NEW,CATLG,DELETE),
//             SPACE=(CYL,(50,10),RLSE),
//             DCB=(RECFM=FB,LRECL=500,BLKSIZE=0)
//SYSIN    DD  DUMMY
//*
//*-------------------------------------------------------------------*
//*  IEBCOPY - COPY PDS MEMBERS                                       *
//*-------------------------------------------------------------------*
//PDSCP    EXEC PGM=IEBCOPY
//SYSPRINT DD  SYSOUT=*
//SYSUT1   DD  DSN=&HLQ..SOURCE.LOADLIB,DISP=SHR
//SYSUT2   DD  DSN=&HLQ..TARGET.LOADLIB,DISP=SHR
//SYSIN    DD  *
  COPY OUTDD=SYSUT2,INDD=SYSUT1
  SELECT MEMBER=((CUSTEXTR,,R),(IMSBATCH,,R))
/*
//*
//*-------------------------------------------------------------------*
//*  IEBUPDTE - UPDATE PDS MEMBERS                                    *
//*-------------------------------------------------------------------*
//UPDATE   EXEC PGM=IEBUPDTE,PARM=NEW
//SYSPRINT DD  SYSOUT=*
//SYSUT1   DD  DSN=&HLQ..SOURCE.COPYLIB,DISP=SHR
//SYSUT2   DD  DSN=&HLQ..SOURCE.COPYLIB,DISP=SHR
//SYSIN    DD  *
./ ADD NAME=NEWCOPY
       01  NEW-COPYBOOK.
           05  FIELD1      PIC X(10).
           05  FIELD2      PIC 9(05).
./ ENDUP
/*
//*
//*-------------------------------------------------------------------*
//*  IEBCOMPR - COMPARE DATA SETS                                     *
//*-------------------------------------------------------------------*
//COMPARE  EXEC PGM=IEBCOMPR
//SYSPRINT DD  SYSOUT=*
//SYSUT1   DD  DSN=&HLQ..FILE.OLD,DISP=SHR
//SYSUT2   DD  DSN=&HLQ..FILE.NEW,DISP=SHR
//SYSIN    DD  *
  COMPARE TYPORG=PS
/*
//*
//*-------------------------------------------------------------------*
//*  IEHLIST - LIST CATALOG ENTRIES                                   *
//*-------------------------------------------------------------------*
//LISTCAT  EXEC PGM=IEHLIST
//SYSPRINT DD  SYSOUT=*
//DASD     DD  UNIT=SYSDA,VOL=SER=PROD01,DISP=SHR
//SYSIN    DD  *
  LISTVTOC VOL=SYSDA=PROD01,FORMAT
/*
//*
//*-------------------------------------------------------------------*
//*  IDCAMS - AMS UTILITY                                             *
//*-------------------------------------------------------------------*
//IDCAMS   EXEC PGM=IDCAMS
//SYSPRINT DD  SYSOUT=*
//SYSIN    DD  *
  LISTCAT ENTRIES(&HLQ..VSAM.*) ALL
  PRINT INDATASET(&HLQ..VSAM.CUSTMAST) -
        COUNT(100) -
        CHARACTER
/*
//*
