<div align="center">

<h1>xrabi</h1>

<a href="https://github.com/OpenXiRang/xrspec"><img alt="spec" src="https://img.shields.io/badge/spec-v2.0.0-4C6A92?style=flat-square"></a>
<img alt="lang" src="https://img.shields.io/badge/lang-BH+BSV-4C6A92?style=flat-square">
<a href="LICENSE-MIT"><img alt="MIT" src="https://img.shields.io/badge/MIT-5E81AC?style=flat-square"></a>
<a href="LICENSE-APACHE"><img alt="Apache-2.0" src="https://img.shields.io/badge/Apache--2.0-6D8CB5?style=flat-square"></a>
<a href="LICENSE-MULAN"><img alt="MulanPSL-2.0" src="https://img.shields.io/badge/MulanPSL--2.0-8FC6D6?style=flat-square"></a>

<sub>OpenXiRang L1 frozen algebraic narrow-waist contracts (B1–B11: channels, buses, TechABI/AnalogAbi, PhyLinkABI, and role sockets).</sub>

</div>

<hr>

### Contract Planes (B1–B11)

- **1A Channel & Scheduling Algebra (`ChanAbi`, `SysAtom`)**: `ZeroWaitChan`, `ElasticChan`, `CreditChan`, `PortSigma`, `OrderFence`, `ResetKind`.
- **1B Protocol & Target Planes (`Stream`, `RegIf`, `MemIf`, `CohIf`, `D2DIf`, `EventIf`, `SysIf`, `Pad`, `Bus`, `CipherAbi`, `TechAbi`, `AnalogAbi`)**: orthogonal protocol waists, `CipherKeystreamIfc`, six physical target sockets, phantom-typed `PowerRail`/`AnalogNet` rails, synthesizable AMS leaf interfaces (`TechDelayLineIfc`, `TechRingOscIfc`, `TechPowerStageIfc`), five mixed-signal sockets (`TechBgrIfc`, `TechPorIfc`, `TechCompIfc`, `TechSarFrontendIfc`, `TechDacFrontendIfc`), and RF front-end contracts (`RfAbi`: `RfPort`, `DiffRfPort`, `IqSample`, `IqStreamIfc`, `TechLnaIfc`, `TechMixerIfc`, `TechVcoPllIfc`, `TechPaIfc`).
- **1B Physical Links (`B11 PhyLinkABI`: `SerdesAbi`, `DfiAbi`)**: frozen stateful `LineCodec c st dw sw | c -> st dw sw`, serial upper-waist profiles (`PipeGroupIfc`, `MiiPcsIfc`, `DPhyPpiIfc`, `RdiPhyIfc`), `TechPhyIfc#(lanes, sw)`, and parallel DDR `DfiIfc` (DFI 4.0/5.0).
- **1C Role Sockets & Debug (`SocketAbi`, `Rvfi`, `RvfiPins`)**: tiered `CoreSocketM`/`A`/`S`, `AccelSocket`, `DeviceSocket`, `SubsysSocket`, `DieSocket`, `DmiIfc` DTM/DM split, and RVFI trace records.

<hr>

### Usage

```console
$ ran lint xrabi
$ ran test xrabi
$ ran abi xrabi --lang sv
```

<hr>

### License

Licensed under [MIT](LICENSE-MIT), [Apache-2.0](LICENSE-APACHE), or [MulanPSL-2.0](LICENSE-MULAN).
