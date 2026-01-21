//*********************************************************************
//*  FTPPROC - FTP FILE TRANSFER PROCEDURE                             *
//*  TRANSFERS FILES TO/FROM EXTERNAL SYSTEMS VIA FTP/SFTP             *
//*********************************************************************
//FTPPROC  PROC SCRIPT='FTPSCRIPT',
//         FTPHLQ='PROD.MAINFRM.FTP'
//*
//FTPSTEP  EXEC PGM=FTP,REGION=32M
//SYSPRINT DD  SYSOUT=*
//OUTPUT   DD  SYSOUT=*
//NETRC    DD  DSN=&FTPHLQ..NETRC,DISP=SHR
//INPUT    DD  DSN=&FTPHLQ..SCRIPTS(&SCRIPT),DISP=SHR
//*
//         PEND
//*
