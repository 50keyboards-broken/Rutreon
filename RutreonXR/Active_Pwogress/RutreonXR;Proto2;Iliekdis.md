|   XR   | INDEX | CHANNEL  |  ASSEMBLY  |        BIT        |           DESC            | TABLE / INPUT                                    | ALT-NAME                         |
| :----: | :---: | :------: | :--------: | :---------------: | :-----------------------: | ------------------------------------------------ | -------------------------------- |
|  ESCT  | 0000  |    -     |    ESCT    |                   |                           |                                                  | EON Setting Config Tweaker       |
|        |       |   00-r   |            |       Ab+1B       |                           |                                                  |                                  |
|        |       |  -0r00-  |    AIPF    |       Ab+2B       |                           | 00: Last; 01: A; 10: B                           | Active Instruction Pointer Focus |
|        |       | r--000-  |   XeoP1    |       Ab+2B       |                           | 00: XP; 01: LXP; 10: +XP; 11: -XP                | MECO A Type                      |
|        |       |  -000t   |   XeoP2    |       Ab+2B       |                           | 00: XP; 01: LXP; 10: +XP; 11: -XP                | MECO B Type                      |
|        |       |  t000-   |            |                   |                           |                                                  |                                  |
|        |       |  -0000e  |            |                   |                           |                                                  |                                  |
|        |       | e000000  |            |                   |                           |                                                  |                                  |
| SUMMON | 0001  |    -     |    SMMN    |                   |  Replace A or B or I-OP   |                                                  | OPERAND                          |
|        |       |   00-r   |  ADIRECT   |     2C+RYTEX      |             A             | DATA IN (RYTEX)                                  |                                  |
|        |       |   01-r   |  BDIRECT   |         ^         |             B             | ^                                                |                                  |
|        |       |   10-r   |            |                   |                           |                                                  |                                  |
|        |       |   11-r   |  VARLINK   |    2C-rte--4V     |      VAR \| INSTRUCT      | VARIABLE IN (4V)                                 | (VAR \| I-OPERAND)               |
| INJECT | 0010  |    x     |    INJT    |       FYTEX       |       DATA to AIPF        | DATA IN (FYTEX)                                  | WRITE                            |
|  MOVE  | 0011  |    -     |    MOVE    |     2C+RYTEX      |          # to #           | ADDR IN                                          | READ                             |
|        |       |   00-r   |     A      |         ^         |          From A           | ^                                                | Pull (A) -> (ADDR)               |
|        |       |   01-r   |     B      |         ^         |          From B           | ^                                                | Pull (B) -> (ADDR)               |
|        |       |   10-r   |     RA     |         ^         |           To A            | ^                                                | Push (ADDR) -> (A)               |
|        |       |   11-r   |     RB     |         ^         |           To B            | ^                                                | Push (ADDR) -> (B)               |
|  MECO  | 0100  |    -     |    MECO    |                   |                           |                                                  | Memory Context                   |
|        |       |   00-r   |     A      |     2C+RYTEX      |        Set A ADDR         | ADDR IN                                          | Pointer A ^                      |
|        |       |   01-r   |     B      |         ^         |        Set B ADDR         | ^                                                | Pointer B ^                      |
|        |       |   10-r   |     TA     |    2C-r7L-t13M    |  Set TEMP_A LIFE + ADDR   | LIFESPAN (7L) :L:(13M)                           | TEMP Pointer A ^                 |
|        |       |   11-r   |     TB     |         ^         |  Set TEMP_B LIFE + ADDR   | ^                                                | TEMP Pointer B ^                 |
|  MATH  | 0101  |    -     |    MATH    |                   |                           |                                                  | ARITH                            |
|        |       |   00-r   |    ADD     |     2C+RYTEX      |           A + B           | OUTPUT ADDR IN                                   |                                  |
|        |       |   01-r   |    SUB     |         ^         |           A - B           | ^                                                |                                  |
|        |       |   10-r   |    RDA     |  2C-r6R--t6R-e6M  |    Ruject A + Ruject B    | RujectA (6R) RujectB (6R) :L:Cache (6M)          | Ruject Dual Add                  |
|        |       |   11-r   |    RDS     |         ^         |    Ruject A - Ruject B    | ^                                                | Ruject Dual Sub                  |
| SHIFT  | 0110  |    -     |    SHFT    |     2C+RYTEX      |                           | OUTPUT ADDR IN                                   |                                  |
|        |       |   00-r   |   LSHFT    |         ^         |     Shift A Left by B     | ^                                                |                                  |
|        |       |   01-r   |   RSHFT    |         ^         |    Shift A Right by B     | ^                                                |                                  |
|        |       |   10-r   |     +i     |         ^         |           A + 1           | ^                                                | Increment                        |
|        |       |   11-r   |     -i     |         ^         |           A - 1           | ^                                                | Decrement                        |
| LOGIC  | 0111  |    -     |    LGIC    |     2C+RYTEX      |                           | OUTPUT ADDR IN                                   |                                  |
|        |       |   00-r   |    AND     |         ^         |           A & B           | ^                                                |                                  |
|        |       |   01-r   |     OR     |         ^         |          A \| B           | ^                                                |                                  |
|        |       |   10-r   |    XOR     |         ^         |           A ^ B           | ^                                                |                                  |
|        |       |   11-r   |    NOT     |         ^         |            ~A             | ^                                                |                                  |
| XLOGIC | 1000  |    -     |    XGIC    |     2C+RYTEX      |                           | OUTPUT ADDR IN                                   | Extra Logic                      |
|        |       |   00-r   |   B-NOT    |         ^         |            ~B             | ^                                                |                                  |
|        |       |   01-r   |    XNOR    |         ^         |          A ~^ B           | ^                                                |                                  |
|        |       |   10-r   |   RINGL    |         ^         |     Roll A Left by B      | ^                                                | Rotate Left                      |
|        |       |   11-r   |   RINGR    |         ^         |     Roll A Right by B     | ^                                                | Rotate Right                     |
|  REST  | 1001  |    -     |    REST    |                   |  Rest EON on conditions   |                                                  | SLEEP                            |
|        |       |   00-r   | EMP-Cycles |      2C-r21T      |  Rest for (Input)Cycles   | Cycles (21T)                                     |                                  |
|        |       |   01-r   |  Sync Opt  |   2C-rte1T1B4S    |   Set/Sync SetBool Sync   | Set or Sync (1T) Bool (1B) Sync (4S)             |                                  |
|        |   >   |   10-r   |    EXT     |  2C1Br2PS-te--4P  |   Rest for Port or PARU   | POP (1B) PARU Syncs (2PS) PortID(4P)             | EXTERNAL WAKE                    |
|        |   ^   |    0r    |    Port    |         ^         |       Rest for Port       | ^                                                |                                  |
|        |   ^   |    1r    |    PARU    |         ^         |   Rest for a PARU Sync    | 00:Activity; 01:NoActivity; 10:Idle              |                                  |
|        |       |   11-r   | DeepSleep  |      2C-rte       |        End Process        |                                                  |                                  |
|  AECO  | 1010  |    -     |    AECO    |                   |   Change the EON Contex   |                                                  | Active EON Contex                |
|        |   >   |   000r   |   LOCAL    |                   |        Local Jump         |                                                  |                                  |
|        |   ^   |    r0    |    COND    |       3Cr1B       |    Enable Conditional?    | Bool (1B)                                        |                                  |
|        |   ^   | r-000000 |   GELOC*   |      3Cr-6G       |       GELOC* Flags        | GELOC*(6G)                                       | Jump Flags                       |
|        |   ^   | 0t000000 |    ELSE    |  3Cr{0t000000}A   |         ELSE ADDR         | 7A ADDR                                          |                                  |
|        |   ^   | 0e000000 |    ADDR    |  3Crt{0e000000}A  |         JUMP ADDR         | 7A ADDR                                          |                                  |
|        |       |   001r   |   STACK    |     3Crt7Oe6V     |   Jump to a Loaded VLX    | ADDR OFFSET (7O) VLXID (6V)                      |                                  |
|        |       |   010r   |   STKEX    |       3Crte       |    Jump back to Caller    |                                                  |                                  |
|        |       |   011r   |   SOLVLX   |    3Cr1B-te6V     |   Switch or Load a VLX    | SOL (1B) VLXID (6V)                              | LoadVLX                          |
|        |       |   100r   |   ROAVLX   |   3Cr1B-t7Oe6V    |  Reserve or Accept a VLX  | ROA (1B) ADDR OFFSET (7O) VLXID (6V)             | ReserveVLX                       |
|  RUMI  | 1011  |    -     |    RUTO    |                   |      Manage Rujects       |                                                  | Ruject Manager Interface         |
|        |       |   000r   |    LORU    |   3Cr6R-t3P-e6M   | Load a Ruject into Cache  | RujectID (6R) PMMCH (3P) :L:Cache (6M)           | LoadRuject                       |
|        |   >   |   001r   |    MORU    |     3Cr6R2Dt      |   Move a Ruject to Dest   | RujectID (6R) Destination (2D)                   | MoveRuject                       |
|        |   ^   |   00t    |   PMMCH    |      t3P-e6M      |   Dest is a PMM CHANNEL   | PMMCH (3P) :L:Cache (6M)                         |                                  |
|        |   ^   |   01t    |    PORT    |       e--4P       |      Dest is a Port       | PortID (4P)                                      |                                  |
|        |   ^   |   10t    |    EON     |      e---3E       |       Dest is a EON       | EID (3E)                                         |                                  |
|        |       |   010r   |    MARU    |  3Cr6R--t--6Me6M  | Make a Ruject with Region | RujectID (6R) Begin(6M) End(6M)                  | MakeRuject                       |
|        |       |   011r   |    PARU    | 3Cr6R1B1Bt--6Me6M |  Set Region for incoming  | RujectID KEY (6R) KEY(1B) LOCK(1B) R0(6M) R1(6M) | PassiveRuject                    |
|        |       |   100r   |    META    |    3Cr6R--te6M    |  Extract Ruject Metadata  | RujectID (6R) :L:Cache (6M)                      | Metadata                         |
subject to change.... A LOT