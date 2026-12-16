<div align="center">

<h1>xrabi</h1>

<a href="https://github.com/OpenXiRang/xrspec"><img alt="spec" src="https://img.shields.io/badge/spec-v2.0.0-4C6A92?style=flat-square"></a>
<img alt="lang" src="https://img.shields.io/badge/lang-BH+BSV-4C6A92?style=flat-square">
<a href="LICENSE-MIT"><img alt="MIT" src="https://img.shields.io/badge/MIT-5E81AC?style=flat-square"></a>
<a href="LICENSE-APACHE"><img alt="Apache-2.0" src="https://img.shields.io/badge/Apache--2.0-6D8CB5?style=flat-square"></a>
<a href="LICENSE-MULAN"><img alt="MulanPSL-2.0" src="https://img.shields.io/badge/MulanPSL--2.0-8FC6D6?style=flat-square"></a>

<sub>OpenXiRang L1 frozen three-sublayer contract waist (1A channel algebra · 1B eight-plane lattice + TechABI · 1C role sockets + RVFI).</sub>

</div>

<hr>

### Sublayers

- **1A (`ChanAbi`, `SysAtom`)**: `ZeroWaitChan`, `ElasticChan`, `CreditChan`, `PortSigma`, `OrderFence`, `ResetKind`.
- **1B (`Stream`, `RegIf`, `MemIf`, `CohIf`, `D2DIf`, `EventIf`, `SysIf`, `Pad`, `Bus`, `TechAbi`)**: eight orthogonal protocol planes and six physical target sockets.
- **1B-SerDes (`SerdesAbi`, RC/RFC)**: `SerdesSpeedTier`, `SerdesCoding`, `PrbsMode`, `LoopbackMode`, `PmaLaneIfc`, `PcsPipeIfc`, `LineCodec` (provisional until next full-architecture freeze).
- **1C (`SocketAbi`, `Rvfi`, `RvfiPins`)**: tiered `CoreSocketM`/`A`/`S`, `AccelSocket`, `DeviceSocket`, `SubsysSocket`, `DieSocket`, and RVFI trace records.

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
