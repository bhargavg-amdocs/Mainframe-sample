//*********************************************************************
//*  VSAMPROC - VSAM FILE PROCESSING PROCEDURE                         *
//*  PROVIDES STANDARD VSAM FILE ACCESS WITH ERROR HANDLING            *
//*********************************************************************
//VSAMPROC PROC VSAMFILE='VSAM.FILE',
//         PROG='VSAMPROC',
//         LIB='PROD.MAINFRM.LOADLIB'
//*
//VSAMSTEP EXEC PGM=&PROG,REGION=0M
//STEPLIB  DD  DSN=&LIB,DISP=SHR
//SYSPRINT DD  SYSOUT=*
//SYSOUT   DD  SYSOUT=*
//SYSUDUMP DD  SYSOUT=*
//*
//VSAMDD   DD  DSN=&VSAMFILE,DISP=SHR,
//             AMP=('BUFND=20,BUFNI=10')
//*
//         PEND
//*
