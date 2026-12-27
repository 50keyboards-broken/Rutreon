|   XR   | INDEX | CHANNEL  |  ASSEMBLY  |        BIT        |           DESC            | TABLE / INPUT                                    | ALT-NAME                         |
| :----: | :---: | :------: | :--------: | :---------------: | :-----------------------: | ------------------------------------------------ | -------------------------------- |
|  ESCT  | 0000  |    -     |    ESCT    |                   |                           |                                                  | EON Setting Config Tweaker       |
|        |       |   000r   |    AIPF    |       Ab+2B       |                           | 00: Last; 01: A; 10: B                           | Active Instruction Pointer Focus |
|        |       |  r000-   |   XeoP1    |       Ab+2B       |                           | 00: XP; 01: LXP; 10: +XP; 11: -XP                | MECO A Type                      |
|        |       | r---000- |   XeoP2    |       Ab+2B       |                           | 00: XP; 01: LXP; 10: +XP; 11: -XP                | MECO B Type                      |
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

| :LOCAL: | EON LOCAL           | 000r      | ASSEMBLY PATH       |
| ------- | ------------------- | --------- | ------------------- |
| C0-C63  | CACHE               | e000000   | :L:C#               |
| V0-V15  | VARIABLES           | 1e--0000  | :L:XMEM;V# \| :L:V# |
| SLICE   | SliceBuffer         | 10e000000 | :L:SLICE#           |
| AFR     | AutoFlagRegister    | 11e000001 | :L:XMEM;AFR         |
| RMA     | RujectManagerAccess | 11e000010 | :L:XMEM;RMA         |

|   :L:SLICE   |               SRC               | INDEX |
| :----------: | :-----------------------------: | :---: |
|    000000    | `000r00000000t0000000e00000[0]` |   1   |
|    000001    | `000r00000000t0000000e0000[0]0` |   2   |
|    000010    | `000r00000000t0000000e000[0]00` |   3   |
|    000011    | `000r00000000t0000000e00[0]000` |   4   |
|    000100    | `000r00000000t0000000e0[0]0000` |   5   |
|    000101    | `000r00000000t0000000e[0]00000` |   6   |
|    000110    | `000r00000000t000000[0]e000000` |   7   |
|    000111    | `000r00000000t00000[0]0e000000` |   8   |
|    001000    | `000r00000000t0000[0]00e000000` |   9   |
|    001001    | `000r00000000t000[0]000e000000` |  10   |
|    001010    | `000r00000000t00[0]0000e000000` |  11   |
|    001011    | `000r00000000t0[0]00000e000000` |  12   |
|    001100    | `000r00000000t[0]000000e000000` |  13   |
|    001101    | `000r0000000[0]t0000000e000000` |  14   |
|    001110    | `000r000000[0]0t0000000e000000` |  15   |
|    001111    | `000r00000[0]00t0000000e000000` |  16   |
|    010000    | `000r0000[0]000t0000000e000000` |  17   |
|    010001    | `000r000[0]0000t0000000e000000` |  18   |
|    010010    | `000r00[0]00000t0000000e000000` |  19   |
|    010011    | `000r0[0]000000t0000000e000000` |  20   |
|    010100    | `000r[0]0000000t0000000e000000` |  21   |
|    010101    | `00[0]r00000000t0000000e000000` |  22   |
|    010110    | `0[0]0r00000000t0000000e000000` |  23   |
|    010111    | `[0]00r00000000t0000000e000000` |  24   |
|    011000    | `000r00000000t0000000e0000[00]` |  25   |
|    011001    | `000r00000000t0000000e00[00]00` |  26   |
|    011010    | `000r00000000t0000000e[00]0000` |  27   |
|    011011    | `000r00000000t00000[00]e000000` |  28   |
|    011100    | `000r00000000t000[00]00e000000` |  29   |
|    011101    | `000r00000000t0[00]0000e000000` |  30   |
|    011110    | `000r0000000[0t0]000000e000000` |  31   |
|    011111    | `000r00000[00]0t0000000e000000` |  32   |
|    100000    | `000r000[00]000t0000000e000000` |  33   |
|    100001    | `000r0[00]00000t0000000e000000` |  34   |
|    100010    | `00[0r0]0000000t0000000e000000` |  35   |
|    100011    | `[00]0r00000000t0000000e000000` |  36   |
|    100100    | `000r00000000t0000000e00[0000]` |  37   |
|    100101    | `000r00000000t00000[00e00]0000` |  38   |
|    100110    | `000r00000000t0[0000]00e000000` |  39   |
|    100111    | `000r00000[000t0]000000e000000` |  40   |
|    101000    | `000r0[0000]000t0000000e000000` |  41   |
|    101001    | `[000r0]0000000t0000000e000000` |  42   |
|    101010    | `000r00000000t00000[00e000000]` |  43   |
|    101011    | `000r00000[000t00000]00e000000` |  44   |
|    101100    | `[000r00000]000t0000000e000000` |  45   |
|    101101    | `000r00000000t00[00000e000000]` |  46   |
|    101110    | `00[0r00000000t00]00000e000000` |  47   |
|    101111    | `000r00000000t0[000000e000000]` |  48   |
|    110000    | `[000r00000000t0]000000e000000` |  49   |
| 111111 : SRC | `[000r00000000t0000000e000000]` |  64   |
subject to change.... A LOT