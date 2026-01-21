*********************************************************************
*  LOGWRITE - ASSEMBLER LOG WRITER UTILITY                           *
*  WRITES TIMESTAMPED LOG ENTRIES TO SEQUENTIAL FILE                 *
*********************************************************************
LOGWRITE CSECT
LOGWRITE AMODE 31
LOGWRITE RMODE ANY
*
         SAVE  (14,12),,LOGWRITE_&SYSDATE
         LR    R12,R15              ESTABLISH BASE
         USING LOGWRITE,R12
         LR    R11,R13              SAVE CALLER'S SAVEAREA
         LA    R13,SAVEAREA
         ST    R11,4(,R13)
         ST    R13,8(,R11)
*
*-------------------------------------------------------------------*
*  GET CURRENT TIMESTAMP                                             *
*-------------------------------------------------------------------*
         TIME  DEC,DATETIME,LINKAGE=SYSTEM,DATETYPE=YYYYMMDD
*
*  FORMAT DATE
         MVC   LOGDATE,DATETIME+8   MOVE DATE
         MVI   LOGDATE+4,C'-'
         MVI   LOGDATE+7,C'-'
*
*  FORMAT TIME
         MVC   LOGTIME,DATETIME     MOVE TIME
         MVI   LOGTIME+2,C':'
         MVI   LOGTIME+5,C':'
*
*-------------------------------------------------------------------*
*  OPEN LOG FILE                                                     *
*-------------------------------------------------------------------*
         OPEN  (LOGFILE,(OUTPUT))
         LTR   R15,R15
         BNZ   OPENERR
*
*-------------------------------------------------------------------*
*  GET INPUT MESSAGE FROM PARM                                       *
*-------------------------------------------------------------------*
         L     R2,0(,R1)            GET PARM ADDRESS
         LTR   R2,R2
         BZ    NOPARM
*
         LH    R3,0(,R2)            GET PARM LENGTH
         LTR   R3,R3
         BZ    NOPARM
         CH    R3,=H'100'           MAX 100 CHARS
         BNH   LENOK
         LA    R3,100
LENOK    DS    0H
*
*-------------------------------------------------------------------*
*  BUILD LOG RECORD                                                  *
*-------------------------------------------------------------------*
         MVC   LOGREC,BLANKS        CLEAR RECORD
         MVC   LOGREC(10),LOGDATE   MOVE DATE
         MVI   LOGREC+10,C' '
         MVC   LOGREC+11(8),LOGTIME MOVE TIME
         MVI   LOGREC+19,C' '
         MVI   LOGREC+20,C'|'
         MVI   LOGREC+21,C' '
*
*  MOVE MESSAGE
         BCTR  R3,0                 DECREMENT FOR EX
         EX    R3,MOVEMSG
*
*-------------------------------------------------------------------*
*  WRITE LOG RECORD                                                  *
*-------------------------------------------------------------------*
         PUT   LOGFILE,LOGREC
*
*-------------------------------------------------------------------*
*  CLOSE AND EXIT                                                    *
*-------------------------------------------------------------------*
EXITPGM  DS    0H
         CLOSE (LOGFILE)
         L     R13,4(,R13)
         RETURN (14,12),RC=0
*
OPENERR  DS    0H
         WTO   'LOGWRITE: OPEN FAILED FOR LOG FILE',ROUTCDE=(11)
         L     R13,4(,R13)
         RETURN (14,12),RC=8
*
NOPARM   DS    0H
         MVC   LOGREC+22(20),=CL20'NO MESSAGE PROVIDED'
         PUT   LOGFILE,LOGREC
         B     EXITPGM
*
*-------------------------------------------------------------------*
*  EXECUTED INSTRUCTION                                              *
*-------------------------------------------------------------------*
MOVEMSG  MVC   LOGREC+22(0),2(R2)   MOVE MESSAGE
*
*-------------------------------------------------------------------*
*  DATA AREAS                                                        *
*-------------------------------------------------------------------*
SAVEAREA DS    18F
*
DATETIME DS    0CL16
         DS    CL8                  TIME
         DS    CL8                  DATE
*
LOGDATE  DS    CL10
LOGTIME  DS    CL8
LOGREC   DS    CL133
BLANKS   DC    CL133' '
*
*-------------------------------------------------------------------*
*  DCB FOR LOG FILE                                                  *
*-------------------------------------------------------------------*
LOGFILE  DCB   DDNAME=LOGOUT,                                          X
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
         END   LOGWRITE
