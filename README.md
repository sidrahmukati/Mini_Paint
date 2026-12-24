# Mini Paint (8086 Assembly)

A VGA graphics-mode (`13h`) interactive drawing program written in 16-bit 8086 Assembly for **TASM** and **DOSBox**.

## Controls
- **Left Mouse Click (Top Palette):** Select from 7 colours (Red, Green, Blue, Yellow, Magenta, Cyan, White)
- **Left Mouse Drag (Canvas):** Draw pixels in the active colour or erase a 5x5 area
- **`E` Key:** Toggle Eraser on/off
- **`C` Key:** Clear the drawing canvas
- **`Esc` Key:** Exit back to DOS

## Build & Run in DOSBox
```bat
mount c c:\tasm
c:
tasm paint.asm
tlink paint.obj
paint
```

## Included Files
- `PAINT.ASM` — Complete refined 8086 assembly source code
- `mini_paint_report.pdf` — 8-section COAL project documentation
- `README.md` — Project overview and build instructions
