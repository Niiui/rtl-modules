# RTL Catalog

This file groups the repository contents by function and adds a short note for each code or simulation file.

## `examples/magnitude_demo/`

| File | Category | Note |
| --- | --- | --- |
| `magnitude1.sv` | Standalone magnitude approximation | Fixed-point magnitude estimator using max/min and two alternative approximations.
| `mla.sv` | Standalone magnitude approximation | Pipelined magnitude linear approximation module.
| `mla_tb.sv` | Testbench | Minimal testbench for `mla.sv`.

## `src/modules/fts/`

| File | Category | Note |
| --- | --- | --- |
| `edge_detection.v` | Detection logic | Edge detector used in the reconstruction chain.
| `equal_phase_interpolation.v` | Interpolation | Equal-phase interpolation stage.
| `equal_phase_points.v` | Point generation | Produces phase-aligned sampling points.
| `fft.v` | FFT top | FFT top-level wrapper.
| `fft_config_fsm.v` | Control FSM | Drives FFT configuration sequencing.
| `fft_data_fsm.v` | Control FSM | Drives FFT input/output data flow.
| `filter_top.v` | Front-end filtering | Top-level filter wrapper for the FTS pipeline.
| `fsm_4x.v` | Timing/control | Auxiliary FSM for oversampling or multi-rate control.
| `fts.v` | System top | Connects filtering and signal reconstruction stages.
| `linear_interpolation.v` | Interpolation | Linear interpolation helper block.
| `magnitude.v` | Magnitude | Magnitude estimation block.
| `pchip.v` | Interpolation | Top-level PCHIP wrapper.
| `pchip_diff.v` | PCHIP helper | Derivative calculation helper.
| `pchip_end_slope.v` | PCHIP helper | Endpoint slope helper.
| `pchip_interpolate.v` | PCHIP helper | Core interpolation stage.
| `pchip_slopes.v` | PCHIP helper | Slope generation logic.
| `piecelin.v` | Interpolation | Piecewise linear interpolation block.
| `piecewise_cubic_hermite_interpolation.v` | Interpolation | Full PCHIP pipeline wrapper.
| `signal_delay.v` | Delay line | Sample delay / alignment block.
| `signal_reconstruction.v` | Reconstruction | Main signal reconstruction pipeline.
| `sig_rec_tb_backup.v` | Testbench backup | Saved testbench snapshot for signal reconstruction.
| `zero_crossing.v` | Detection logic | Zero-crossing detector.
| `zero_crossing2.v` | Detection logic | Alternate zero-crossing detector implementation.
| `zero_detection.v` | Detection logic | Zero detector stage.
| `zero_point.v` | Detection logic | Extracts a single zero-crossing point.
| `zero_points.v` | Detection logic | Extracts multiple zero-crossing points.

## `src/modules/adc/`

| File | Category | Note |
| --- | --- | --- |
| `adc.sv` | ADC top | Top-level ADC acquisition and SPI timing control.
| `adc_clk_gen.sv` | Clock generation | ADC clock generation logic.
| `adc_clk_gen_tb.sv` | Testbench | Testbench for the ADC clock generator.
| `adc_if.v` | Interface wrapper | Verilog interface / wrapper for ADC signals.
| `adc_spi_ctrl.v` | SPI control | SPI control logic for the ADC path.
| `clk_3.v` | Clock divider | Clock division helper.
| `clk_3_tb.v` | Testbench | Testbench for `clk_3.v`.
| `ctrl.sv` | Control logic | Higher-level acquisition control.
| `precise_divider.v` | Divider | Divider used for timing generation.
| `sv_adc_if.sv` | SystemVerilog interface | SV interface definition for ADC signals.
| `tb_adc_spi.v` | Testbench | SPI-centric ADC testbench.
| `tb_adc.v` | Testbench | Main ADC top-level testbench.
| `tb_div.v` | Testbench | Divider testbench.
| `tb_sv_adc.sv` | Testbench | SystemVerilog testbench for the ADC interface.

## `src/modules/fft/`

| File | Category | Note |
| --- | --- | --- |
| `fft_1024.sv` | FFT wrapper | Wrapper around the 1024-point FFT IP.
| `magnitude1.sv` | Magnitude | Magnitude stage used with FFT output.
| `tb_fft.sv` | Testbench | FFT verification testbench.
| `sData2_bin2.mem` | Memory init | Input data memory image.

## `src/modules/fifo/`

| File | Category | Note |
| --- | --- | --- |
| `fifo1.sv` | FIFO | First FIFO implementation.
| `fifo2.sv` | FIFO | Second FIFO implementation or variant.

## `src/modules/fir/`

| File | Category | Note |
| --- | --- | --- |
| `interp_filter.sv` | FIR / interpolation filter | FIR-based interpolation filter.

## `src/modules/fixed_point_arithmetic_parameterized/`

| File | Category | Note |
| --- | --- | --- |
| `qadd.v` | Fixed-point arithmetic | Parameterized fixed-point adder.
| `qdiv.v` | Fixed-point arithmetic | Parameterized fixed-point divider.
| `qmult.v` | Fixed-point arithmetic | Parameterized fixed-point multiplier.
| `qtwosComp.v` | Fixed-point arithmetic | Two's-complement helper.
| `top.v` | Demo top | Top-level wrapper for the arithmetic blocks.
| `tb/qadd_tf.v` | Testbench | Adder testbench.
| `tb/qdiv_tf.v` | Testbench | Divider testbench.
| `tb/qmult_tf.v` | Testbench | Multiplier testbench.

## `src/modules/interp/`

| File | Category | Note |
| --- | --- | --- |
| `diff.sv` | Interpolation helper | Difference / slope helper.
| `interp1.sv` | Interpolation | Basic linear interpolation stage.
| `interp1_tb.sv` | Testbench | Testbench for `interp1.sv`.
| `linear_interpolation.sv` | Interpolation | Linear interpolation module.
| `linear_interpolation2.sv` | Interpolation | Alternate linear interpolation module.
| `linear_interp_tb.sv` | Testbench | Testbench for linear interpolation.
| `lininterp.sv` | Interpolation | Linear interpolation wrapper.
| `parainterp.sv` | Interpolation | Parametric interpolation block.
| `pw_interp.sv` | Interpolation | Piecewise interpolation block.

## `src/modules/rc_filter/`

| File | Category | Note |
| --- | --- | --- |
| `rc_filter.v` | Analog-style model | RC low-pass filter model.
| `rc_filter_tb.v` | Testbench | Testbench for the RC filter model.
| `hex_short.txt` | Memory init | Short hex input stimulus.

## `src/modules/sqrt/`

| File | Category | Note |
| --- | --- | --- |
| `magnitude1.sv` | Magnitude | Magnitude approximation module.
| `magnitude2.sv` | Magnitude | Alternate magnitude approximation module.
| `mla.sv` | Magnitude | Magnitude linear approximation module.
| `tb/mla_tb.sv` | Testbench | Testbench for `mla.sv`.

## `src/modules/uart/`

| File | Category | Note |
| --- | --- | --- |
| `top.v` | UART top | UART top-level wrapper.
| `uart_rx.v` | UART receiver | UART receive path.
| `uart_tx.v` | UART transmitter | UART transmit path.

## `src/modules/uart_packet/`

| File | Category | Note |
| --- | --- | --- |
| `packet_code.v` | Packet coding | Packet encoding logic.
| `packet_decode.v` | Packet decoding | Packet decoding logic.
| `top_uart_packet.v` | Packet UART top | Top-level UART packet wrapper.
| `uart_rx.v` | UART receiver | Receiver reused for packet mode.
| `uart_top.v` | UART top | UART integration wrapper.
| `uart_tx.v` | UART transmitter | Transmit logic reused for packet mode.

## `src/modules/uart_sv/`

| File | Category | Note |
| --- | --- | --- |
| `uart_pkg.sv` | Package | Shared UART package definitions.
| `uart_rx.sv` | UART receiver | SystemVerilog UART receiver.
| `uart_tx.sv` | UART transmitter | SystemVerilog UART transmitter.
| `tb/uart_rx_tb.sv` | Testbench | Receiver testbench.
| `tb/uart_tx_tb.sv` | Testbench | Transmitter testbench.

## `src/modules/xpm-cdc-testbench/`

| File | Category | Note |
| --- | --- | --- |
| `readme.txt` | Notes | XPM CDC testbench notes.
| `systemverilog/xpm_cdc_tb.sv` | Testbench | CDC primitive testbench.

## `src/modules/xpm-fifo-testbench/`

| File | Category | Note |
| --- | --- | --- |
| `readme.txt` | Notes | XPM FIFO testbench notes.
| `systemverilog/xpm_fifo_tb.sv` | Testbench | FIFO primitive testbench.

## `projects/fir_da/project_1/`

This directory is a Vivado project snapshot. It contains a mix of source imports, simulation collateral, project files, and generated implementation artifacts.

### Source-like files worth keeping in the archive

| File | Category | Note |
| --- | --- | --- |
| `project_1.srcs/sources_1/imports/program/filter_da.v` | Source RTL | FIR DA filter implementation.
| `project_1.srcs/sources_1/imports/program/filter_da_16.v` | Source RTL | 16-bit FIR DA variant.
| `project_1.srcs/sources_1/imports/fir/interp_filter.sv` | Source RTL | Imported interpolation filter.
| `project_1.srcs/sources_1/imports/interp/peak_detr.sv` | Source RTL | Peak detection helper.
| `project_1.srcs/sources_1/imports/interp/zero_detr.sv` | Source RTL | Zero detection helper.
| `project_1.srcs/sim_1/imports/program/filter_da_tb.v` | Testbench | FIR DA testbench.
| `project_1.srcs/sim_1/imports/program/filter_da_16_tb.v` | Testbench | 16-bit FIR DA testbench.
| `project_1.srcs/sim_1/imports/new/tb.v` | Testbench | Additional simulation testbench.
| `project_1.srcs/sim_1/new/tb_fft.sv` | Testbench | FFT simulation testbench.
| `project_1.srcs/sim_1/new/lininterp_tb.sv` | Testbench | Linear interpolation testbench.

### Generated or tool-managed files

| Area | Category | Note |
| --- | --- | --- |
| `project_1.gen/` | Generated IP output | Vivado-generated simulation and synthesis collateral.
| `project_1.cache/` | Generated IP output | Vivado cache data.
| `project_1.runs/` | Generated implementation output | Synthesis and implementation runs.
| `project_1.sim/` | Generated simulation output | XSim and simulation run products.
| `project_1.hw/` | Hardware export | Hardware manager metadata.
| `project_1.ip_user_files/` | Project support files | IP-specific user files and simulation scripts.
| `project_1.xpr` | Vivado project file | Main project definition.
| `vivado.jou` and `*.backup.jou` | Vivado log files | Command journals from Vivado sessions.
| `filter_da_tb_behav.wcfg`, `lininterp_tb_behav.wcfg`, `tb_fft_behav.wcfg` | Waveform configs | Saved waveform views for simulation.

## Suggested archive priority

1. Keep the source RTL and testbenches first.
2. Keep memory/init files and waveform configs if you want reproducible simulations.
3. Keep the Vivado project snapshot only if you want a full historical archive.
4. Remove generated run/cache/sim folders if you want a lighter repository.
