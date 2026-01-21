/* REXX ****************************************************************
*  VSAMUTIL - REXX UTILITY FOR VSAM FILE OPERATIONS                   *
*  DEMONSTRATES: VSAM ACCESS FROM REXX, ERROR HANDLING                *
*******************************************************************/

PARSE ARG OPERATION VSAMFILE KEYVALUE

/* VALIDATE ARGUMENTS */
IF OPERATION = '' THEN DO
   SAY 'USAGE: VSAMUTIL <OPERATION> <VSAMFILE> [KEYVALUE]'
   SAY 'OPERATIONS: READ, WRITE, UPDATE, DELETE, BROWSE'
   EXIT 4
END

OPERATION = TRANSLATE(OPERATION)

/* LOG START */
SAY DATE('S') TIME() '| VSAMUTIL STARTED'
SAY DATE('S') TIME() '| OPERATION:' OPERATION
SAY DATE('S') TIME() '| VSAM FILE:' VSAMFILE

/* ALLOCATE VSAM FILE */
"ALLOC FI(VSAMDD) DA('"VSAMFILE"') SHR"
IF RC <> 0 THEN DO
   SAY 'ERROR: FAILED TO ALLOCATE VSAM FILE RC='RC
   EXIT 8
END

/* PERFORM REQUESTED OPERATION */
SELECT
   WHEN OPERATION = 'READ' THEN CALL DO_READ
   WHEN OPERATION = 'WRITE' THEN CALL DO_WRITE
   WHEN OPERATION = 'UPDATE' THEN CALL DO_UPDATE
   WHEN OPERATION = 'DELETE' THEN CALL DO_DELETE
   WHEN OPERATION = 'BROWSE' THEN CALL DO_BROWSE
   OTHERWISE DO
      SAY 'ERROR: UNKNOWN OPERATION:' OPERATION
      EXIT 4
   END
END

/* FREE VSAM FILE */
"FREE FI(VSAMDD)"

SAY DATE('S') TIME() '| VSAMUTIL COMPLETED'
EXIT 0

/*-------------------------------------------------------------------*/
/* DO_READ - READ RECORD BY KEY                                      */
/*-------------------------------------------------------------------*/
DO_READ:
   IF KEYVALUE = '' THEN DO
      SAY 'ERROR: KEY VALUE REQUIRED FOR READ'
      RETURN
   END
   
   /* POSITION TO KEY */
   ADDRESS LINKMVS "POINT VSAMDD '"KEYVALUE"'"
   IF RC <> 0 THEN DO
      SAY 'RECORD NOT FOUND FOR KEY:' KEYVALUE
      RETURN
   END
   
   /* READ RECORD */
   "EXECIO 1 DISKR VSAMDD"
   IF RC = 0 THEN DO
      PULL RECORD
      SAY 'RECORD FOUND:' RECORD
   END
   ELSE DO
      SAY 'ERROR READING RECORD RC='RC
   END
   
   RETURN

/*-------------------------------------------------------------------*/
/* DO_BROWSE - BROWSE ALL RECORDS                                    */
/*-------------------------------------------------------------------*/
DO_BROWSE:
   SAY 'BROWSING VSAM FILE...'
   SAY COPIES('-', 80)
   
   RECCOUNT = 0
   
   /* READ ALL RECORDS */
   "EXECIO * DISKR VSAMDD (STEM REC. FINIS"
   IF RC <> 0 & RC <> 2 THEN DO
      SAY 'ERROR READING VSAM FILE RC='RC
      RETURN
   END
   
   DO I = 1 TO REC.0
      SAY 'REC' RIGHT(I, 6, '0') ':' REC.I
      RECCOUNT = RECCOUNT + 1
      
      /* LIMIT OUTPUT */
      IF RECCOUNT >= 100 THEN DO
         SAY '... (SHOWING FIRST 100 RECORDS)'
         LEAVE
      END
   END
   
   SAY COPIES('-', 80)
   SAY 'TOTAL RECORDS:' REC.0
   
   RETURN

/*-------------------------------------------------------------------*/
/* DO_WRITE - WRITE NEW RECORD                                       */
/*-------------------------------------------------------------------*/
DO_WRITE:
   SAY 'WRITE OPERATION NOT YET IMPLEMENTED'
   RETURN

/*-------------------------------------------------------------------*/
/* DO_UPDATE - UPDATE EXISTING RECORD                                */
/*-------------------------------------------------------------------*/
DO_UPDATE:
   SAY 'UPDATE OPERATION NOT YET IMPLEMENTED'
   RETURN

/*-------------------------------------------------------------------*/
/* DO_DELETE - DELETE RECORD BY KEY                                  */
/*-------------------------------------------------------------------*/
DO_DELETE:
   SAY 'DELETE OPERATION NOT YET IMPLEMENTED'
   RETURN

/*-------------------------------------------------------------------*/
/* ERROR HANDLING                                                    */
/*-------------------------------------------------------------------*/
SYNTAX:
ERROR:
   SAY 'REXX ERROR AT LINE' SIGL ':' ERRORTEXT(RC)
   EXIT 16
