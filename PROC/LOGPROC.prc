//*********************************************************************
//*  LOGPROC - STANDARD LOGGING PROCEDURE                              *
//*  PROVIDES CONSISTENT LOGGING ACROSS ALL JOBS                       *
//*********************************************************************
//LOGPROC  PROC LOGMSG='DEFAULT LOG MESSAGE',
//         LOGLVL='INFO',
//         LOGDSN=''
//*
//WRITELOG EXEC PGM=LOGWRITE
//STEPLIB  DD  DSN=&HLQ..LOADLIB,DISP=SHR
//SYSPRINT DD  SYSOUT=*
//LOGOUT   DD  DSN=&LOGDSN,DISP=MOD
//SYSIN    DD  *,SYMBOLS=JCLONLY
&LOGLVL|&LOGMSG
/*
//         PEND
//*
