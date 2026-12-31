# Planetary rover — B specifications

This example accompanies BReinCLI 1.1.0. It models a rover that must
inspect four designated scientific sites and return to its base while
respecting accessibility, mobility and energy constraints.

The four grid resolutions (12 × 12, 24 × 24, 32 × 32 and 48 × 48)
describe the same 250 × 250 m parcel of Jezero. Each is supplied in
both decomposed and monolithic form.

## Project structure

| Path | Contents |
| --- | --- |
| `BRein.json` | Project configuration and available instances |
| `specifications/decomposed/` | Mobility, Energy and Mission machines, shared terrain parameters, traversal definitions and composition rules |
| `specifications/monolithic/` | Single-machine reference models with their supporting machines |
| `profiles/` | Favourable, intermediate and degraded stochastic mobility profiles |
| `rewards/` | Six B reward expressions, the goal predicate and their B evaluation context |
| `policies/` | Policy synthesis parameters for each objective |
| `terrain/` | Terrain geometry and scenario data for each grid |

The B machines and definitions are the same as those supplied with the
binary distribution. This model-only package is independent of the
operating system and contains no engine source code or executables.
For visualization, use the complete rover example included in the
platform-specific BReinCLI distribution.

## Requirements

- [BReinCLI 1.1.0](https://breincli.github.io/#downloads).
- [ProB CLI](https://prob.hhu.de/download/#latest-release)
  (version 1.16.1-final used in the experiments), including its
  accompanying libraries and the Java runtime required by its parser.

## Reproduce an experiment

On macOS or Linux, set the paths to the extracted BReinCLI distribution,
the ProB executable and this model directory:

```sh
export PROBCLI=/absolute/path/to/ProB/probcli
export BREIN_THREADS=7
BREIN=/absolute/path/to/BReinCLI/brein
MODEL=/absolute/path/to/rover
OUTPUT=results-12x12

"$BREIN" explore "$MODEL" "$OUTPUT" --instance decomposed/jezero_12x12

"$BREIN" import "$MODEL" "$OUTPUT" --instance decomposed/jezero_12x12 --profile Intermediaire

"$BREIN" solve "$MODEL" "$OUTPUT" Completion --instance decomposed/jezero_12x12 --profile Intermediaire
```

On Windows, the equivalent commands in PowerShell are:

```powershell
$env:PROBCLI = 'C:/path/to/ProB/probcli.exe'
$env:BREIN_THREADS = '7'
$brein = 'C:/path/to/BReinCLI/brein.exe'
$model = 'C:/path/to/rover'
$output = 'results-12x12'

& $brein explore $model $output --instance decomposed/jezero_12x12
& $brein import $model $output --instance decomposed/jezero_12x12 --profile Intermediaire
& $brein solve $model $output Completion --instance decomposed/jezero_12x12 --profile Intermediaire
```

For the 12 × 12 decomposed instance, the expected MDP contains
158,876 states, 299,414 state–action pairs and 588,812 labelled transitions.

## Other configurations

- **Representations:** `decomposed`, `monolithic`.
- **Grids:** `jezero_12x12`, `jezero_24x24`, `jezero_32x32`, `jezero_48x48`.
- **Profiles:** `Favorable`, `Intermediaire`, `Degrade`.
- **Objectives:** `Completion`, `RiskAverse`, `RiskAvoidance`,
  `EnergyAware`, `Balanced`, `Transverse`.

Choose the representation and grid with `--instance`, for example
`decomposed/jezero_48x48`. Use a fresh output directory for each instance.
A local exploration can be reused for different stochastic profiles,
and an imported MDP can be reused for different rewards.

The terrain model uses HiRISE data from NASA/JPL/University of Arizona.
The energy parameters and stochastic profiles are scenario assumptions,
not calibrated measurements of rover operation.
