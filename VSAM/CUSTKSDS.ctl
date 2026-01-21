//*********************************************************************
//*  CUSTKSDS - VSAM KSDS DEFINITION FOR CUSTOMER MASTER FILE         *
//*  IDCAMS CONTROL STATEMENTS                                         *
//*********************************************************************
  DELETE PROD.MAINFRM.VSAM.CUSTMAST CLUSTER PURGE
  SET MAXCC=0
  
  DEFINE CLUSTER (                                     -
           NAME(PROD.MAINFRM.VSAM.CUSTMAST)           -
           INDEXED                                      -
           KEYS(10 0)                                   -
           RECORDSIZE(500 500)                          -
           SHAREOPTIONS(2 3)                            -
           CYLINDERS(100 20)                            -
           FREESPACE(20 10)                             -
           SPEED                                        -
           ERASE                                        -
           REUSE                                        -
           SPANNED                                      -
         )                                             -
         DATA (                                        -
           NAME(PROD.MAINFRM.VSAM.CUSTMAST.DATA)      -
           CONTROLINTERVALSIZE(4096)                    -
         )                                             -
         INDEX (                                       -
           NAME(PROD.MAINFRM.VSAM.CUSTMAST.INDEX)     -
           CONTROLINTERVALSIZE(2048)                    -
         )

//*------------------------------------------------------------
//* ALTERNATE INDEX FOR CUSTOMER NAME
//*------------------------------------------------------------
  DELETE PROD.MAINFRM.VSAM.CUSTMAST.NAMEIX CLUSTER PURGE
  SET MAXCC=0
  
  DEFINE AIX (                                         -
           NAME(PROD.MAINFRM.VSAM.CUSTMAST.NAMEIX)    -
           RELATE(PROD.MAINFRM.VSAM.CUSTMAST)         -
           KEYS(50 10)                                  -
           RECORDSIZE(60 70)                            -
           NONUNIQUEKEY                                 -
           UPGRADE                                      -
           CYLINDERS(10 5)                              -
         )                                             -
         DATA (                                        -
           NAME(PROD.MAINFRM.VSAM.CUSTMAST.NAMEIX.DATA) -
         )                                             -
         INDEX (                                       -
           NAME(PROD.MAINFRM.VSAM.CUSTMAST.NAMEIX.INDEX) -
         )

  BLDINDEX INDATASET(PROD.MAINFRM.VSAM.CUSTMAST)      -
           OUTDATASET(PROD.MAINFRM.VSAM.CUSTMAST.NAMEIX)

  DEFINE PATH (                                        -
           NAME(PROD.MAINFRM.VSAM.CUSTMAST.NAMEPATH)  -
           PATHENTRY(PROD.MAINFRM.VSAM.CUSTMAST.NAMEIX) -
         )

//*------------------------------------------------------------
//* LISTCAT TO VERIFY
//*------------------------------------------------------------
  LISTCAT ENTRIES(PROD.MAINFRM.VSAM.CUSTMAST) ALL
