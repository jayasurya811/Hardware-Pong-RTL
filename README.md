# Hardware-Pong-RTL
An arcade-style Ping Pong game that has many features created using Verilog in an FPGA. Features dynamic paddles, random power-ups, and an unbeatable boss.

---
 
## Abstract
 
This project presents an FPGA-based implementation of both two player and CPU mode Ping Pong Game using Verilog HDL. The objective is to showcase the capabilities of FPGA platforms in real-time, interactive digital environments. The game logic comprising ball kinematics, paddle movement, collision physics, and dynamic score tracking is implemented entirely through synchronous logic, finite state machines (FSMs) and peripheral interfacing. The game is displayed on a VGA-compatible monitor, interfaced with the FPGA. The project serves as a practical exploration of hardware-software integration, digital design principles, and real-time embedded systems, making it an engaging demonstration of FPGA-based gaming applications.
 
---
 
## Introduction
 
Pong is one of the earliest and most iconic arcade games, challenging two players to control paddles and rally a ball across the screen without letting it pass their side. Originally introduced in 1972 by Atari, it laid the foundation for the entire video game industry and remains a timeless example of simple yet engaging real-time gameplay.
 
This project implements the Pong Game on the Nexys4 Artix 7 DDR FPGA board using Verilog HDL, displaying it on a VGA compatible monitor. Unlike software-based implementations that rely on microcontrollers or processors, this version of the game is entirely hardware-driven. The FPGA directly handles user input, game logic, collision detection, and VGA output generation. This approach ensures low-latency gameplay and serves as a hands-on demonstration of FPGA capabilities in real-time digital systems.
 
To elevate the classic mechanics, this version includes several advanced features:
- A **"Noob Switch"** that toggles between slow-motion for demonstrations and high-speed for competition
- A **CPU mode** with both beatable and "unbeatable" difficulty levels
- A **Power-Up system** that dynamically doubles paddle size for seven seconds
 
These elements require precise timing control and memory handling to maintain a seamless user experience across the Welcome and End screens.
 
---
 
## Methodology
 
### Description of the Game
 
Pong is a classic arcade-style game where two players control paddles on opposite sides of a rectangular play field. The objective is to deflect a continuously moving ball past the opponent's paddle, scoring a point each time the ball crosses their boundary. The game becomes progressively more intense as the ball speed varies depending on where it strikes the paddle, requiring precise positioning and quick reactions to outplay the opponent. **The first player to reach three points wins the game.**
 
The paddle movement is controlled in two directions — up and down — using external input buttons on the FPGA board. Each player controls their respective paddle independently, and the paddle moves continuously in the chosen direction as long as the button is held. The movement follows a fixed update rate dictated by a clock signal, ensuring smooth and consistent gameplay experience.
 
The game also features a CPU mode, where Player 1's paddle is replaced by a CPU opponent that automatically tracks the ball's position, providing a single-player experience.
 
The ball's movement is governed by continuous horizontal and vertical velocity components, with its direction reversing upon contact with the top and bottom borders or either player's paddle. When the ball strikes a paddle, the speed is adjusted based on the region of contact — hitting the edges of the paddle results in a faster ball, while hitting the center results in a slower one, adding a strategic element to paddle positioning.
 
To add unpredictable gameplay, the project uses a **Linear Feedback Shift Register (LFSR)** as a hardware-based pseudorandom generator. By sampling the LFSR's bit patterns at the moment of a side-wall collision, the system assigns a new random velocity to the ball, ensuring every round follows a unique path. Additionally, the LFSR dictates the randomized timing and coordinates for power-up spawns, such as the paddle-doubling bonus. This hardware-driven randomness prevents repetitive patterns and transforms the classic simulation into a dynamic, competitive experience.
 
---
 
## Implementation
 
The Pong game is implemented in Verilog HDL on a Nexys 4 DDR FPGA, using a **six-state FSM** (`START`, `RESET`, `WAIT`, `IDLE`, `PLAY`, `MISS`) to manage game flow and scoring. Ball physics and paddle interactions are handled via registers, featuring a five-zone segmented paddle system that dynamically adjusts ball speed between 5 and 11 pixels per frame. To ensure fluid gameplay, a custom VGA controller generates 640×480 synchronization signals at 60Hz, using look-ahead logic for collision detection to prevent "tunneling" at high speeds.
 
Beyond core mechanics, the system integrates advanced hardware features including a CPU opponent with dual difficulty levels and a power-up system that doubles paddle height. A Linear Feedback Shift Register (LFSR) ensures randomized serves. All elements — from the dotted center line to the score digits — are rendered in real-time through a priority-based combinational display block synchronized to the onboard 100MHz oscillator.
 
---
 
## Hardware
 
The system is implemented on a **Nexys4 Artix 7 DDR FPGA board**. The Nexys 4 board is a complete, ready-to-use digital circuit development platform based on the latest Artix-7™ Field Programmable Gate Array (FPGA) from Xilinx. With its large, high-capacity FPGA (Xilinx part number `XC7A100TCSG324`), generous external memories, and collection of USB, Ethernet, and other ports, the Nexys 4 can host designs ranging from introductory combinational circuits to powerful embedded processors.
 
Several built-in peripherals — including an accelerometer, temperature sensor, MEMs digital microphone, a speaker amplifier, and a lot of I/O devices — allow the Nexys 4 to be used for a wide range of designs without needing any other components.
 
### Nexys 4 FPGA Board Peripherals
 
**User Interface & Display:**
- 16 user switches
- 16 user LEDs
- Two 4-digit 7-segment displays
- Two tri-color LEDs
 
**Communication & Storage:**
- USB-UART Bridge
- Micro SD card connector
- Serial Flash
- 16Mbyte CellularRAM
- Digilent USB-JTAG port for FPGA programming and communication
- USB HID Host for mice, keyboards, and memory sticks
 
**Graphics & Audio:**
- 12-bit VGA output
- PWM audio output
- PDM microphone
 
**Sensors & Connectivity:**
- 3-axis accelerometer
- Temperature sensor
- 10/100 Ethernet PHY
 
**Expansion & Interfacing:**
- Four Pmod ports
- Pmod for XADC signals
 
---
 
## Verilog HDL Modules
 
### `top_fsmpaddleswithball.v`
 
The `pong_game_top` module is the top-level module that controls the Pong game on an FPGA, integrating various subsystems such as VGA display, score display, ball and paddle physics, powerup management, and AI opponent control. It interfaces with several components including VGA signals, seven-segment displays for score visualization, and paddle input controls.
 
**Input Ports:**
- `pad1[1:0]`, `pad2[1:0]` — Directional button controls
- `noob_switch`, `cpu_switch`, `boss_cpu` — Mode selection switches
- Clock and reset signals
 
**Output Ports:**
- `vga_r`, `vga_g`, `vga_b` — VGA color signals
- `hsync`, `vsync` — Synchronization signals
- `ssd_digit`, `ssd_an` — Seven-segment display signals
 
This module instantiates several specialized submodules to manage the system's complexity. A VGA controller handles pixel scanning and synchronization, while the `random_generator_dx_dy` and `random_generator_power_ups` modules utilize 8-bit and 20-bit LFSRs respectively to generate unpredictable ball directions and item spawn coordinates. Timing is regulated by a suite of clock dividers (120Hz, 60Hz, and 500Hz) that drive paddle movement, ball physics, and the `sevenseg_score` module, which multiplexes player scores across the hardware display.
 
#### Six-State FSM
 
| State | Description |
|-------|-------------|
| `START` | Displays the welcome screen |
| `RESET` | Resets scores, paddles, and ball to default positions |
| `WAIT` | Waits until no button is pressed before proceeding |
| `IDLE` | Ball remains stationary at screen center awaiting input |
| `PLAY` | Ball moves with LFSR-latched random serve direction |
| `MISS` | Displays end screen on win, or returns to `WAIT` to continue |
 
Ball position is tracked using signed 10-bit registers `ball_x` and `ball_y`, with movement computed each 60Hz cycle. Collision detection uses look-ahead position wires to predict the ball's next position before committing the update, preventing tunneling at higher speeds.
 
#### CPU Opponent
 
Activated by the `cpu_switch`, the CPU mode offers two difficulty levels via the `boss_cpu` switch:
- **Beatable CPU**: Reacts only when the ball is within 200 pixels of the left paddle, moves at current ball speed.
- **Unbeatable CPU**: Reacts from halfway across the court, moves at ball speed plus 4 pixels per frame — guaranteeing interception.
 
Both modes include a center-drift behavior when the ball is moving away, making the CPU appear more natural.
 
#### Paddle Physics
 
The paddle uses a **five-zone segmented contact model** where ball speed varies between 5 and 8 pixels per frame depending on which vertical region of the paddle the ball contacts. Edge zones produce the highest speed, while the center zone produces the slowest, rewarding precise positioning.
 
Variable paddle height registers support the powerup system where paddle height doubles from 70 to 140 pixels for 420 cycles upon powerup collection.
 
---
 
### `clock_divider.v`
 
Generates multiple lower-frequency clocks from the FPGA's 100 MHz system clock:
 
| Clock | Frequency | Purpose |
|-------|-----------|---------|
| Pixel clock | 25 MHz | VGA controller — stable, flicker-free video output |
| Random gen clock | 120 Hz | Random power-up generation |
| Game loop clock | 60 Hz | Ball and paddle movement |
| Display clock | 500 Hz | Seven-segment display multiplexing |
 
---
 
### `random_generator_dx_dy.v`
 
Responsible for the **Random Serve** mechanic. Implements a compact **8-bit LFSR** that shifts at the main system clock frequency. Because the LFSR cycles millions of times per second during the IDLE state, the exact state is impossible to predict when the start button is pressed.
 
- **Bit 0** controls the polarity of horizontal direction (`dx`)
- **Bit 7** controls the polarity of vertical direction (`dy`)
 
This ensures every game round begins with a unique diagonal path.
 
---
 
### `rand_generator_power_up.v`
 
The core randomness engine for the game's dynamic elements. Utilizes a **20-bit LFSR** running at every 120Hz clock cycle. Feedback is generated by XORing the 19th, 16th, 13th, and 12th bits, ensuring a high-periodicity cycle.
 
The raw LFSR output is mapped to the VGA coordinate system:
- **X-coordinate**: Constrained within the playable horizontal field
- **Y-coordinate**: Offset to avoid top/bottom boundary spawning
- **`pu_time`**: Randomized timer dictating intervals between power-up appearances
 
---
 
### `power_ups.v`
 
The high-level controller for the power-up lifecycle. Operates using a **dual-clock architecture** (120Hz monitoring, 60Hz execution). Maintains a `pu_active` state — when inactive, increments an internal timer until it reaches the randomized threshold. Once triggered, it latches the current X and Y coordinates so the power-up stays fixed on screen. Resets upon `pu_collected` signal (triggered by ball collision).
 
---
 
### `sevseg_score.v`
 
Manages real-time score visualization on the Nexys 4 DDR's onboard **eight-digit seven-segment display** using **Time-Division Multiplexing** at 500Hz. The rapid switching far exceeds the human eye's flicker-fusion threshold, so both scores appear steadily illuminated simultaneously.
 
Includes a hardware decoder that translates the 2-bit binary score into 8-bit active-low patterns to render digits 0 through 3.
 
---
 
### `vga_controller.v`
 
The critical hardware interface between the game's rendering logic and the physical display monitor. Driven by a **25 MHz pixel clock**, it generates precise `hsync` and `vsync` pulses for **640×480 resolution at 60Hz**.
 
Maintains continuous horizontal and vertical counters (`h_counter`, `v_counter`) that export live pixel coordinates to the renderer, enabling real-time rendering of paddles, ball, and score. RGB color data is only transmitted during the active visible display period.
 
**VGA Timing Specifications:**
 
| Symbol | Parameter | Vertical | Horizontal |
|--------|-----------|----------|------------|
| T_S | Sync pulse | 16.7ms / 416,800 clks / 521 lines | 32 µs / 800 clks |
| T_disp | Display time | 15.36ms / 384,000 clks / 480 lines | 25.6 µs / 640 clks |
| T_pw | Pulse width | 64 µs / 1,600 clks / 2 lines | 3.84 µs / 96 clks |
| T_fp | Front porch | 320 µs / 8,000 clks / 10 lines | 640 ns / 16 clks |
| T_bp | Back porch | 928 µs / 23,200 clks / 29 lines | 1.92 µs / 48 clks |
 
---
 
### `renderer.v`
 
A complex **combinational block** responsible for the game's entire visual presentation. Evaluates live pixel coordinates against internal positional registers of all game entities.
 
- Uses **Cartesian boundary conditions** to draw rectangular objects (paddles, center line)
- Implements a **geometric squared-distance equation** to render the ball as a solid circle
- Handles **hierarchical visual layering** — integrates real-time score graphics from `score_screen` sub-module
- Uses **hardcoded coordinate mapping** to dynamically draw typography for start menu and victory screens directly from logic gates
 
---
 
### `score_screen.v`
 
A dedicated graphics sub-component for rendering live player scores directly onto the VGA display. Uses **combinational logic** to dynamically draw block-style numbers (0 to 3) by illuminating specific predefined pixel rows and columns. No external memory or pre-built font ROM is required.
 
---
 
## Results
 
### Gameplay Performance
- Paddles respond to user inputs with minimal latency
- VGA display correctly renders: ball, paddles, borders, centre line, and power-up block
- Start screen, game over screen, and winner text render correctly
- Ball speed variation based on paddle contact region works correctly
- Power-up system works correctly — paddle doubles in size and resets after 8 seconds
- Noob mode and Boss CPU mode function as intended
 
### VGA Output
- Achieved **640×480 resolution at 60Hz**, complying with standard VGA timing specifications
- Color encoding implemented successfully — ball, paddles, borders, and text rendered in white against black background
- All game elements accurately mapped to pixel coordinates
 
### FPGA Resource Utilization
- Registers efficiently used for real-time ball and paddle position tracking
- Game state management across all FSM states
- VGA synchronization signals (`hsync`, `vsync`) generated glitch-free
 
### Game Features
- Ball physics: accurate wall and paddle bouncing ✅
- Ball speed variation based on paddle contact region ✅
- Random ball direction per round via LFSR ✅
- Collision detection: ball-paddle deflection and scoring ✅
- CPU opponent real-time ball tracking ✅
- Score tracking on VGA monitor and 7-segment display ✅
- Power-up: paddle doubles on collection, resets after 8 seconds ✅
- Noob mode reduces speed for beginners ✅
- Unbeatable CPU tracks more aggressively than regular CPU ✅
 
---
 
## User Input and Controls
 
The game supports real-time user input via push buttons on the FPGA. Directional changes are registered instantly, ensuring smooth gameplay.
 
### Pin Mappings
 
| Signal | Pin |
|--------|-----|
| `cpu_switch` | J15 |
| `boss_cpu` | L16 |
| `noob_switch` | V10 |
| `pad1[1]` | P17 |
| `pad1[0]` | P18 |
| `pad0[1]` | M18 |
| `pad0[0]` | M17 |
 
---
 
## Testing and Debugging
 
### Milestone 1: Initial Ball Movement
Successfully implemented basic ball motion with wall collision detection using if-else conditions and clock-controlled updates, laying the foundation for real-time gameplay.
 
### Milestone 2: Paddle Motion
Implemented logic for paddle motion using user inputs through push buttons on FPGA, with restrictions on paddle motion after collisions with top and bottom walls.
 
### Milestone 3: Classic Pong Game Theme
Coded the border, middle dotted line, paddles and ball as a Classic Pong game theme VGA renderer.
 
### Milestone 4: Integration of Ball and Paddles with Scores
Integrated ball and paddle motion. Displayed scores on screen and 7-segment display on FPGA.
 
### Milestone 5: Start and Game Over Screen
Implemented game start screen and game over screen. Game over screen is displayed when any player scores 3 points.
 
### Milestone 6: CPU Mode
Integrated an automated opponent logic that tracks the ball's vertical position and adjusts the left paddle's movement based on two selectable difficulty tiers, ranging from a reactive "beatable" level to a predictive "unbeatable" algorithm.
 
---
 
## Future Scope
 
### 1. Addition of Sound
Upgrading from basic PWM tones to a dedicated DAC-based audio system for polyphonic sound effects, including distinct noises for hits, scores, and power-up activations.
 
### 2. PS/2 Keyboard Integration for Controls
Currently, direction control is handled through physical pushbuttons on the FPGA board. A more versatile approach would be interfacing a PS/2 keyboard with the FPGA to allow standard directional key inputs.
 
### 3. Advanced Physics & Multi-Ball
Implementing "spin" mechanics where paddle velocity affects the ball's bounce angle, and adding support for multiple balls simultaneously using enhanced memory tracking.
 
### 4. Pause/Resume
A hardware clock-enable toggle to "freeze" the ball and paddle registers. This would stop all movement and timers while keeping the VGA output active, ensuring a static, flicker-free image until gameplay is resumed.
 
---
 
## References
- [Nexys4 DDR FPGA Board Manual](https://digilent.com/reference/_media/nexys4-ddr%3Anexys4ddr_rm.pdf)
- [IEEE Snake Game on FPGA](https://ieee.nitk.ac.in/virtual_expo/report/76)
- [Basic Hardware Pong - GitHub](https://github.com/Amy-Liao/FPGAboard-PongGame)
- [Pong Game on FPGA - YouTube](https://www.youtube.com/watch?v=GeGtfDYy8bo)
- [Project F – Beginning FPGA Graphics](https://projectf.io/posts/fpga-graphics/)
 
---
 
## Team
 
### Mentors
- Jaya Surya
- Shreyan Ghosh
- Rupankar
 
### Mentees
- Rahi Pakhale
- Gowrinanda R.
