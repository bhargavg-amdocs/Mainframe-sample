*********************************************************************
*  ABENDHND - ASSEMBLER ABEND HANDLER                                *
*  PROVIDES RECOVERY FROM ABENDS AND GENERATES DIAGNOSTIC INFO       *
*********************************************************************
ABENDHND CSECT
ABENDHND AMODE 31
ABENDHND RMODE ANY
*
         SAVE  (14,12),,ABENDHND_&SYSDATE
         LR    R12,R15              ESTABLISH BASE
         USING ABENDHND,R12
         LR    R11,R13              SAVE CALLER'S SAVEAREA ADDR
         LA    R13,SAVEAREA         POINT TO MY SAVEAREA
         ST    R11,4(,R13)          CHAIN SAVEAREAS
         ST    R13,8(,R11)
*
*-------------------------------------------------------------------*
*  ESTABLISH ESTAE FOR RECOVERY                                      *
*-------------------------------------------------------------------*
         LA    R2,ESTAERTN          POINT TO ESTAE ROUTINE
         ESTAE (R2),CT,PARAM=ESTAPRM
         LTR   R15,R15              CHECK RETURN CODE
         BNZ   NOESTAE              BRANCH IF ESTAE FAILED
*
*-------------------------------------------------------------------*
*  LOG PROGRAM ENTRY                                                 *
*-------------------------------------------------------------------*
         MVC   LOGMSG,=CL100'ABENDHND ENTERED - ESTAE ESTABLISHED'
         BAS   R14,WRITELOG
*
*-------------------------------------------------------------------*
*  OPEN LOG FILE                                                     *
*-------------------------------------------------------------------*
         OPEN  (LOGFILE,(OUTPUT))
         LTR   R15,R15
         BNZ   OPENERR
*
*-------------------------------------------------------------------*
*  GET ABEND INFORMATION FROM PARAMETER                              *
*-------------------------------------------------------------------*
         L     R2,0(,R1)            GET PARM ADDRESS
         LTR   R2,R2
         BZ    NOPARM
*
         MVC   JOBNAME,0(R2)        SAVE JOB NAME
         MVC   ABENDMSG,8(R2)       SAVE ABEND MESSAGE
*
*-------------------------------------------------------------------*
*  FORMAT AND WRITE ABEND LOG RECORD                                 *
*-------------------------------------------------------------------*
         TIME  DEC                  GET CURRENT TIME
         ST    R0,TIMEWORD
         ST    R1,DATEWORD
*
         MVC   LOGREC,BLANKS        CLEAR LOG RECORD
         MVC   LOGREC(8),JOBNAME    MOVE JOB NAME
         MVC   LOGREC+9(8),=CL8'ABENDED'
         MVC   LOGREC+18(80),ABENDMSG
*
         PUT   LOGFILE,LOGREC
*
*-------------------------------------------------------------------*
*  WRITE TO WTO FOR OPERATOR NOTIFICATION                            *
*-------------------------------------------------------------------*
         MVC   WTOMSG+4(80),LOGREC
         WTO   MF=(E,WTOMSG)
*
*-------------------------------------------------------------------*
*  CLOSE FILES AND EXIT                                              *
*-------------------------------------------------------------------*
EXITPGM  DS    0H
         CLOSE (LOGFILE)
*
         ESTAE 0                    CANCEL ESTAE
*
         L     R13,4(,R13)          RESTORE CALLER'S SAVEAREA
         RETURN (14,12),RC=0
*
*-------------------------------------------------------------------*
*  ERROR ROUTINES                                                    *
*-------------------------------------------------------------------*
NOESTAE  DS    0H
         MVC   LOGMSG,=CL100'ERROR: ESTAE FAILED'
         BAS   R14,WRITELOG
         B     EXITPGM
*
OPENERR  DS    0H
         MVC   LOGMSG,=CL100'ERROR: OPEN FAILED FOR LOG FILE'
         BAS   R14,WRITELOG
         B     EXITPGM
*
NOPARM   DS    0H
         MVC   LOGMSG,=CL100'WARNING: NO PARAMETER RECEIVED'
         BAS   R14,WRITELOG
         B     EXITPGM
*
*-------------------------------------------------------------------*
*  ESTAE RECOVERY ROUTINE                                            *
*-------------------------------------------------------------------*
ESTAERTN DS    0H
         USING *,R15
         LR    R12,R15
         DROP  R15
         USING ESTAERTN,R12
*
*  GET ABEND CODE FROM SDWA
         L     R2,4(,R1)            GET SDWA ADDRESS
         USING SDWA,R2
*
         MVC   ABNDCODE,SDWAACMP    GET COMPLETION CODE
         MVC   ABNDREAS,SDWAREXN    GET REASON CODE
*
*  LOG THE ABEND
         MVC   LOGMSG,=CL100'ESTAE RECOVERY ENTERED'
         BAS   R14,WRITELOG
*
*  FORMAT ABEND CODE FOR LOGGING
         UNPK  ABNDDISP(9),ABNDCODE(5)
         TR    ABNDDISP,HEXTAB-240
         MVC   LOGMSG,=CL100' '
         MVC   LOGMSG(15),=C'ABEND CODE: '
         MVC   LOGMSG+15(8),ABNDDISP
         BAS   R14,WRITELOG
*
*  REQUEST RETRY
         SETRP RC=4,RETADDR=EXITPGM,FRESDWA=YES
*
         DROP  R2
*
*-------------------------------------------------------------------*
*  WRITE LOG SUBROUTINE                                              *
*-------------------------------------------------------------------*
WRITELOG DS    0H
         WTO   MF=(E,WTOLOG)
         BR    R14
*
*-------------------------------------------------------------------*
*  DATA AREAS                                                        *
*-------------------------------------------------------------------*
SAVEAREA DS    18F
ESTAPRM  DS    F
TIMEWORD DS    F
DATEWORD DS    F
*
JOBNAME  DS    CL8
ABENDMSG DS    CL80
ABNDCODE DS    XL4
ABNDREAS DS    XL4
ABNDDISP DS    CL9
*
LOGMSG   DS    CL100
LOGREC   DS    CL133
BLANKS   DC    CL133' '
*
HEXTAB   DC    C'0123456789ABCDEF'
*
WTOMSG   WTO   '                                                       X
                                         ',ROUTCDE=(2,11),MF=L
WTOLOG   WTO   '                                                       X
                                         ',ROUTCDE=(11),MF=L
*
*-------------------------------------------------------------------*
*  DCB FOR LOG FILE                                                  *
*-------------------------------------------------------------------*
LOGFILE  DCB   DDNAME=ABENDLOG,                                        X
               DSORG=PS,                                               X
               MACRF=(PM),                                             X
               RECFM=FB,                                               X
               LRECL=133
*
*-------------------------------------------------------------------*
*  REGISTER EQUATES                                                  *
*-------------------------------------------------------------------*
R0       EQU   0
R1       EQU   1
R2       EQU   2
R3       EQU   3
R4       EQU   4
R5       EQU   5
R6       EQU   6
R7       EQU   7
R8       EQU   8
R9       EQU   9
R10      EQU   10
R11      EQU   11
R12      EQU   12
R13      EQU   13
R14      EQU   14
R15      EQU   15
*
         IHASDWA                    SDWA MAPPING MACRO
         END   ABENDHND
