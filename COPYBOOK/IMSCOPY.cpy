      *****************************************************************
      *  IMSCOPY - IMS DB/DC COMMON COPYBOOK                           *
      *  CONTAINS IMS RELATED VARIABLES AND CONSTANTS                  *
      *  VERSION: 1.0                                                  *
      *****************************************************************
      *
      *    IMS STATUS CODES
       01  IMS-STATUS-CODES.
           05  IMS-SC-OK           PIC X(02) VALUE SPACES.
           05  IMS-SC-NOT-FOUND    PIC X(02) VALUE 'GE'.
           05  IMS-SC-END-DB       PIC X(02) VALUE 'GB'.
           05  IMS-SC-NO-PATH      PIC X(02) VALUE 'GA'.
           05  IMS-SC-NOT-UNIQUE   PIC X(02) VALUE 'GK'.
           05  IMS-SC-DUPLICATE    PIC X(02) VALUE 'II'.
           05  IMS-SC-UPDATE-FAIL  PIC X(02) VALUE 'DA'.
           05  IMS-SC-NO-SEGMENT   PIC X(02) VALUE 'AC'.
           05  IMS-SC-AUTH-FAIL    PIC X(02) VALUE 'FD'.
      *
      *    DL/I FUNCTION CODES
       01  IMS-DLI-FUNCTIONS.
           05  DLI-GU              PIC X(04) VALUE 'GU  '.
           05  DLI-GN              PIC X(04) VALUE 'GN  '.
           05  DLI-GNP             PIC X(04) VALUE 'GNP '.
           05  DLI-GHU             PIC X(04) VALUE 'GHU '.
           05  DLI-GHN             PIC X(04) VALUE 'GHN '.
           05  DLI-GHNP            PIC X(04) VALUE 'GHNP'.
           05  DLI-ISRT            PIC X(04) VALUE 'ISRT'.
           05  DLI-REPL            PIC X(04) VALUE 'REPL'.
           05  DLI-DLET            PIC X(04) VALUE 'DLET'.
           05  DLI-CHKP            PIC X(04) VALUE 'CHKP'.
           05  DLI-ROLB            PIC X(04) VALUE 'ROLB'.
           05  DLI-SYNC            PIC X(04) VALUE 'SYNC'.
      *
      *    IMS MFS DEFINITIONS
       01  IMS-MFS-AREA.
           05  MFS-MOD-NAME        PIC X(08).
           05  MFS-MID-NAME        PIC X(08).
           05  MFS-SEGMENT-LEN     PIC S9(04) COMP.
           05  MFS-ZZ              PIC S9(04) COMP.
           05  MFS-TRANCODE        PIC X(08).
           05  MFS-DATA            PIC X(1920).
      *
      *    IMS COMMON PCB MASK
       01  IMS-PCB-MASK.
           05  PCB-DBD-NAME        PIC X(08).
           05  PCB-SEG-LEVEL       PIC X(02).
           05  PCB-STATUS-CODE     PIC X(02).
           05  PCB-PROC-OPTIONS    PIC X(04).
           05  PCB-RESERVED        PIC S9(05) COMP.
           05  PCB-SEG-NAME        PIC X(08).
           05  PCB-KEY-LENGTH      PIC S9(05) COMP.
           05  PCB-NUM-SENS-SEGS   PIC S9(05) COMP.
           05  PCB-KEY-FEEDBACK    PIC X(256).
      *
      *    IMS CHECKPOINT ID
       01  IMS-CHKP-AREA.
           05  CHKP-ID             PIC X(08).
           05  CHKP-AREA1          PIC X(256).
           05  CHKP-AREA2          PIC X(256).
           05  CHKP-AREA3          PIC X(256).
           05  CHKP-AREA4          PIC X(256).
      *
      *    IMS WORK AREAS
       01  IMS-WORK-AREAS.
           05  IMS-WORK-STATUS     PIC X(02).
           05  IMS-WORK-SEGMENT    PIC X(08).
           05  IMS-WORK-KEY        PIC X(256).
           05  IMS-WORK-LENGTH     PIC S9(04) COMP.
           05  IMS-WORK-LEVEL      PIC 9(02).
           05  IMS-WORK-CALL-CT    PIC S9(09) COMP VALUE 0.
      *
