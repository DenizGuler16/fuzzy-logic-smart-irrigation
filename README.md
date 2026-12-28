# Smart Irrigation Control System

**Mamdani fuzzy logic controller for irrigation-duration decisions**

**Academic team project** · MTE422 Fuzzy Logic Control · Kadir Has University · December 2026

## Project overview

This MATLAB simulation investigates how a fuzzy inference controller can recommend different irrigation durations based on soil moisture and temperature. The aim was to design an interpretable control strategy and evaluate its response under several simulated operating conditions, rather than build a physical irrigation system.

| Parameter | Range |
| --- | --- |
| Soil moisture | 0–100% |
| Temperature | 0–40 °C |
| Irrigation duration | 0–20 minutes |
| Fuzzy rules | 9 |
| High-moisture cut-off | 80% (MATLAB logic outside the FIS) |

## Control architecture

```mermaid
flowchart LR
    M[Soil moisture] --> FIS[Mamdani fuzzy inference]
    T[Temperature] --> FIS
    FIS --> R[Raw irrigation duration]
    R --> C{Moisture at least 80 percent?}
    M --> C
    C -->|Yes| Z[Zero minutes]
    C -->|No| U[Use raw FIS output]
    Z --> S[Simplified soil moisture model]
    U --> S
    S -->|Next step| M
```

### Fuzzy inference design

The Fuzzy Logic Toolbox model uses three linguistic membership functions per variable, with trapezoidal functions at the low and high ends and triangular functions in the middle. Overlap allows gradual transitions between linguistic states.

| Variable | Linguistic states |
| --- | --- |
| Soil moisture | Dry, Medium, Wet |
| Temperature | Cold, Normal, Hot |
| Irrigation duration | Short, Medium, Long |

Inference settings: Mamdani; minimum AND and implication; maximum OR and aggregation; centroid defuzzification.

### Rule base

| Soil moisture / Temperature | Cold | Normal | Hot |
| --- | --- | --- | --- |
| Dry | Medium | Long | Long |
| Medium | Short | Medium | Long |
| Wet | Short | Short | Short |

The nine rules represent the team's selected design logic, not experimentally calibrated crop requirements.

## MATLAB implementation

The controller was built with `mamfis`, `addInput`, `addOutput`, `addMF` and `addRule`. The `evalfis` function evaluates input pairs; MATLAB visualization and a simplified recursive simulation were used to study behavior. The FIS was saved with `writeFIS` and loaded again with `readfis`.

### Design improvement: high-moisture cut-off

The initial fuzzy controller could request a small, nonzero watering duration even in very wet soil. To address this, the MATLAB implementation applies a separate condition: when moisture is at least 80%, the applied duration is zero. Otherwise, it uses the raw FIS output.

This condition is **outside the saved FIS**, so its raw control surface does not include the cut-off.

## Selected simulation results

These are the documented raw FIS outputs, before the high-moisture stop condition.

| Soil moisture | Temperature | Raw duration |
| --- | --- | --- |
| 10% | 35 °C | 17.114 min |
| 25% | 32 °C | 16.638 min |
| 50% | 22 °C | 9.000 min |
| 75% | 30 °C | 8.009 min |
| 90% | 10 °C | 1.344 min |

At 30 °C, the additional MATLAB condition produced the following results:

| Moisture | Raw FIS | Adjusted duration |
| --- | --- | --- |
| 60% | 13.700 min | 13.700 min |
| 70% | 10.952 min | 10.952 min |
| 75% | 8.009 min | 8.009 min |
| 80% | 1.602 min | 0 min |
| 90% | 1.602 min | 0 min |
| 100% | 1.602 min | 0 min |

## Simplified closed-loop simulation

The next-step moisture was represented by a bounded discrete model:

$$M_{k+1}=\min(100,\max(0,M_k+\alpha T_k-\beta))$$

Here, $M_k$ is soil moisture, $T_k$ is the applied duration in minutes, $\alpha=0.4$ is an assumed irrigation-effect coefficient, and $\beta=1$ is the assumed loss per simulation step. These coefficients are illustrative, not experimentally calibrated.

For an initial moisture of 25% and temperature of 30 °C, the simulated moisture approached approximately **79.7% after 20 steps**. The saved FIS and in-memory FIS also returned approximately 16.6379 minutes at the selected 25%, 32 °C test point, verifying that test of the saved model.

## Original MATLAB visual results

These nine figures were exported from the academic MATLAB project. They show simulated controller behavior, not physical sensor readings or field measurements.

### Control surface

![Original MATLAB fuzzy irrigation control surface](04_Control_Surface.png)

### Initial versus improved controller

![Original MATLAB initial versus improved controller](05_Initial_vs_Improved.png)

### Simulated closed-loop response

| Soil moisture response | Irrigation duration response |
| --- | --- |
| ![Original MATLAB soil moisture response](06_Soil_Moisture_Response.png) | ![Original MATLAB irrigation duration response](07_Irrigation_Duration_Response.png) |

Additional original figures:
- [Soil moisture membership functions](01_Soil_Moisture_MF.png)
- [Temperature membership functions](02_Temperature_MF.png)
- [Irrigation duration membership functions](03_Irrigation_Duration_MF.png)
- [Different initial moisture conditions](08_Different_Initial_Conditions.png)
- [Different temperature conditions](09_Different_Temperatures.png)

## My contribution

As part of a two-person academic team, I worked on the MATLAB model, membership functions and rules, simulation tests, and technical reporting.

## Limitations and future work

This is a software-only model. No physical soil sensors, pump, water flow measurements, crop-specific calibration or field experiments were used. The moisture-loss coefficient is constant and temperature affects the controller, not a calibrated evaporation model. Real hardware, measured soil response, plant-specific requirements and hysteresis around the threshold would be useful next steps.

## Repository scope

This public technical case study uses the final MTE422 report and FIS model as its source of project facts. The repository now includes the original final MATLAB script and FIS model with publication permission. The full academic submission and personal information are not included. Simulation results are reported, not claimed as independent measurements.

### Source files and reproduction

- [Smart_Irrigation_Final.m](Smart_Irrigation_Final.m) — builds the Mamdani controller, evaluates input scenarios, runs the simplified simulations and exports figures.
- [SmartIrrigation_Final.fis](SmartIrrigation_Final.fis) — final fuzzy inference system.
- Requirements: MATLAB with Fuzzy Logic Toolbox. Run `Smart_Irrigation_Final.m` in its working folder. The script saves the FIS and generated PNG figures in that folder and verifies the reloaded FIS against the original for a selected input.

These are preserved academic project files; an independent execution of the shared copy was not verified during publication.

## Technical references

- [MathWorks: Mamdani Fuzzy Inference System](https://www.mathworks.com/help/fuzzy/mamfis.html)
- [MathWorks: Fuzzy inference system modeling](https://www.mathworks.com/help/fuzzy/fuzzy-inference-system-modeling.html)
- [MathWorks: Evaluate fuzzy inference system](https://www.mathworks.com/help/fuzzy/evalfis.html)

[Back to my engineering portfolio](https://github.com/DenizGuler16)
