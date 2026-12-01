// Project Craton, the technical talk, RISC-V Ottawa, 30 November 2026.

#let dark = false // <-- set to true for the dark theme

#let theme = if dark {
  (
    paper: rgb("#11141a"),
    cline: rgb("#262b34"),
    ink: rgb("#e6e7eb"),
    mute: rgb("#848a96"),
    accent: rgb("#c08070"),
  )
} else {
  (
    paper: rgb("#f7f5f0"),
    cline: rgb("#e4e0d6"),
    ink: rgb("#1a1c20"),
    mute: rgb("#6a6d75"),
    accent: rgb("#8c4a3e"),
  )
}
#let paper = theme.paper
#let cline = theme.cline
#let ink = theme.ink
#let mute = theme.mute
#let accent = theme.accent

// The six areas of the roadmap, and the tracker milestones under each.
#let milestone-labels = ([Core], [Interrupts], [SoC], [Software], [Measurement], [Layout])
#let milestone-ids = ([M00–M02], [M03], [M04–M07], [M08–M09], [M10], [M11])

// ---------------------------------------------------------------------------

#set document(
  title: "Project Craton: what we are building",
  author: "Yusef Karim",
)

#set page(
  width: 33.867cm,
  height: 19.05cm, // 16:9
  margin: (top: 1.55cm, bottom: 1.4cm, left: 2.2cm, right: 2.2cm),
  fill: paper,
)

#set text(
  font: "Fira Sans",
  size: 20pt,
  fill: ink,
  lang: "en",
  region: "ca",
)
#set par(leading: 0.72em, spacing: 0.95em)

#let wordmark(size: 24pt) = text(size: size, weight: 800, tracking: -0.5pt)[
  RISC#text(fill: accent)[-V] #text(weight: 500, fill: ink)[Ottawa]
]

#let kicker(s) = text(size: 15pt, weight: 700, fill: accent, tracking: 2.5pt)[#upper(s)]

#let footer-page-count() = context place(bottom + right, dy: 0.78cm, text(size: 11pt, fill: mute)[
  #counter(page).display() / #context counter(page).final().first()
])

#let footer() = {
  place(bottom + left, dy: 0.78cm, kicker("project craton"))
  footer-page-count()
}

#let slide(title, body) = {
  grid(
    columns: (1fr, auto),
    align: (left + horizon, right + horizon),
    block(width: 100%)[
      #set text(size: 26pt, weight: 600, fill: accent, tracking: 0.02em)
      #smallcaps(title)
    ],
    wordmark(size: 15pt),
  )
  v(0.12cm)
  line(length: 100%, stroke: 0.6pt + cline)
  v(0.55cm)
  body
  footer()
  pagebreak(weak: true)
}

#let support(body) = block(above: 1.15em, below: 0pt)[
  #set text(size: 17pt, fill: mute)
  #body
]

#let lead(body) = block(above: 0.2em, below: 0.2em)[
  #set text(size: 34pt, weight: 600, fill: ink)
  #set par(leading: 0.48em)
  #body
]

#let points(size: 25pt, ..items) = block(above: 0.9em, below: 0.4em, {
  set text(size: size)
  stack(spacing: 0.85em, ..items
    .pos()
    .map(it => grid(
      columns: (16pt, 1fr),
      column-gutter: 14pt,
      align: (left + horizon, left + top),
      box(width: 16pt, line(length: 100%, stroke: 2pt + accent)), it,
    )))
})

#let dot(n, size: 30pt, active: false) = box(
  width: size,
  height: size,
  radius: 50%,
  fill: if active { accent } else { paper },
  stroke: 1.2pt + (if active { accent } else { cline }),
  align(center + horizon, text(
    size: size * 0.44,
    weight: 600,
    fill: if active { paper } else { mute },
  )[#n]),
)

#let gate-node(size: 30pt, active: false) = box(
  width: size,
  height: size,
  align(center + horizon, rotate(45deg, reflow: false, box(
    width: size * 0.66,
    height: size * 0.66,
    fill: if active { ink } else { paper },
    stroke: 1.2pt + (if active { ink } else { cline }),
  ))),
)

#let chain(nodes, dy) = {
  let n = nodes.len()
  block(width: 100%)[
    #place(
      top + left,
      dx: 100% / (2 * n),
      dy: dy,
      line(length: 100% * (n - 1) / n, stroke: 0.8pt + cline),
    )
    #grid(columns: (1fr,) * n, align: center + top, ..nodes)
  ]
}

#let spine-full(active: (), ids: false) = block(width: 100%, above: 0.6em, below: 1.0em)[
  #chain(
    range(1, 7).map(n => dot(n, active: active.contains(n))) + (gate-node(active: active.contains(7)),),
    15pt,
  )
  #v(0.1em)
  #grid(
    columns: (1fr,) * 7,
    align: center + top,
    gutter: 5pt,
    ..milestone-labels.map(l => text(size: 17pt, fill: ink)[#l]),
    text(size: 17pt, fill: ink, weight: 600)[Sign-off],
  )
  #if ids {
    grid(
      columns: (1fr,) * 7,
      align: center + top,
      gutter: 5pt,
      ..milestone-ids.map(l => text(size: 14pt, fill: mute)[#l]),
      text(size: 14pt, fill: mute)[M12],
    )
  }
]

#let spine-strip(active) = box(width: 40%)[
  #chain(
    range(1, 7).map(n => dot(n, size: 15pt, active: active.contains(n)))
      + (gate-node(size: 15pt, active: active.contains(7)),),
    7pt,
  )
]

#let beat(title, active, ids, questions, claim) = slide(title)[
  #place(bottom + left, dy: 0.2cm, spine-strip(active))
  #text(size: 15pt, fill: mute, tracking: 1pt)[#ids]
  #v(0.3em)
  #lead(claim)
  #v(0.6em)
  #text(size: 17pt, weight: 600, fill: accent)[First questions to answer]
  #points(size: 24pt, ..questions)
]

#let diagram-file = "images/craton-block-diagram.png"
#let diagram-px = (w: 1412, h: 1234)

#let diagram(x0, y0, x1, y1, w: 18cm) = {
  let s = w / (x1 - x0)
  let full = s * diagram-px.w
  block(
    fill: white,
    stroke: 0.8pt + cline,
    radius: 4pt,
    inset: 0.3cm,
    block(width: w, height: s * (y1 - y0), clip: true, move(
      dx: -s * x0,
      dy: -s * y0,
      box(width: s * diagram-px.w, height: s * diagram-px.h)[
        #image(diagram-file, width: 100%, height: 100%, fit: "stretch")
        // Cover the vertical draft label on the drawing's left margin.
        #place(top + left, dx: s * 12, dy: s * 515, rect(width: s * 24, height: s * 260, fill: white))
      ],
    )),
  )
}

#let zoom(title, crop, w: 16.5cm, body) = slide(title)[
  #grid(
    columns: (auto, 1fr),
    column-gutter: 1.1cm,
    align: (left + top, left + top),
    diagram(..crop, w: w), body,
  )
]

#v(1fr)
#block[
  #set text(size: 54pt, weight: 600, tracking: 0.06em)
  PROJECT CRATON
]
#v(-0.25em)
#line(length: 42%, stroke: 2.5pt + accent)
#v(0.6em)
#block[
  #set text(size: 26pt)
  What we are building, and where to start.
]
#v(1fr)
#block[
  #set text(size: 16pt, fill: mute)
  RISC-V Ottawa, 30 November 2026
]
#pagebreak(weak: true)

#slide("Where we left off")[
  #lead[An open-source RISC-V microcontroller, taken all the way to the point a fab could build it.]

  #support[High-level level areas of work:]

  #v(1.2em)
  #spine-full()
]

#slide("Why build another microcontroller?")[
  #points(
    [Learning, top priority],
    [An interrupt controller based on *ACLIC*, the newest RISC-V fast-interrupt specification. Almost no public RTL implements it yet.],
    [A memory system shared by DMA and the core, as on most microcontrollers, so we can measure for ourselves how much interrupts might be delayed during frequent memory access.],
    [Publish our measured results and have Craton as a platform for future improvements and applications.],
  )

  #support[
    Can start by focusing on real-time and RTOS workloads.\
    Every published result can be regenerated by anyone,
    with open tools and no licence.
  ]
]

#slide("The whole chip")[
  #block(above: 0pt, width: 100%, align(center, diagram(0, 48, 1412, 1234, w: 16.1cm)))
  // block[
  //   #points(
  //     size: 22pt,
  //     [A CV32E40X core and an ACLIC interrupt controller.],
  //     [Tightly coupled memories, a boot ROM, and code executing in place from flash.],
  //     [DMA, timers and the usual peripherals on a 32-bit OBI bus bridged to APB.],
  //   )
  //   #support[
  //     Blue boxes are proven IP we inherit. Orange dashed boxes are ours to build or substantially
  //     rework. Green is on-chip memory.
  //   ]
  // ],
]

#zoom("The core complex", (0, 60, 730, 470), w: 14cm)[
  #points(
    size: 20pt,
    [*CV32E40X*, an open, verified 32-bit core from the CORE-V family. We fork it and maintain the fork.],
    [Debug raised to the ratified RISC-V Debug 1.0, reached over JTAG.],
    [A retirement port that always reports what the core executes. Trace and our measurement both hang off it.],
  )
  #support[
    Configured as `rv32imacb` plus the code-size extensions.
  ]
]

#zoom("Interrupts, the reason Craton exists", (150, 90, 1215, 470), w: 15.5cm)[
  #points(
    size: 20pt,
    [*ACLIC* jumps straight to the right handler through a hardware vector table, and saves registers in hardware.],
    [The timer (MTIMER), the DMA engine and every peripheral raise their interrupts through it.],
    [There is no verified ACLIC RTL to borrow. We write it, and test it against the specification.],
  )
  // #support[
  //   ACLIC is five small extensions.
  // Real cycle and area numbers for them feed back into the standard.
  // ]
]

#zoom("Memory, built to contend", (340, 560, 1412, 935), w: 15.5cm)[
  #points(
    size: 20pt,
    [*ITCM*. Can we use it to hold the vector table, handlers and scheduler, so the hot path never waits?],
    [*DTCM*. A single-ported and split into banks. When DMA and the core hit the same bank, what should happen?],
    [Everything else runs in place from QSPI flash, behind a small instruction cache.],
  )
  // #support[
  //   Dual-ported memory would hide the contention we want to measure.
  // ]
]

#zoom("DMA, for peripherals too", (740, 265, 1215, 555), w: 13cm)[
  #points(
    size: 20pt,
    [*iDMA*, a proven engine from the PULP platform, moves data without the core.],
    [Currently doesn't have a a front end for peripherals.],
    [Can we get a UART or SPI raising an iDMA request when its FIFO reaches a watermark?],
  )
  // #support[
  //   That repeatable traffic, landing in the same DTCM banks the core uses, is what the headline
  //   measurement runs against.
  // ]
]

#zoom("Peripherals", (145, 895, 840, 1205), w: 16cm)[
  #points(
    size: 20pt,
    [Keeping it simple.],
    [GPIO, PWM and timers, taken unmodified from PULP.],
    [Two UARTs, SPI, and I2C master(s). All should be able to drive DMA.],
    [A watchdog and maybe some pin multiplexing.],
  )
  #support[
    Each block has its own testbench, so peripheral work can start early and in parallel with everything else.
  ]
]

#slide("How will we know it works?")[
  #points(
    [Every instruction the core retires is checked against a reference model (SAIL or Whisper), running in lockstep.],
    [The official RISC-V architectural tests pass, and so do the core's own assertions.],
    [Random instruction streams run through the lockstep check with zero divergence.]
  )

  #support[
    All of it in one container on your own machine, with open tools: SystemVerilog, Verilator for simulation,
    Yosys for synthesis, and an open physical flow later on.
  ]
]

#slide("Six areas, and a finish line")[
  #spine-full(ids: true)

  #v(0.4em)
  #lead[Thirteen milestones, grouped into six areas.]

  #support[
    The finish line is tapeout-ready: a layout that passes the fab's own checks, packaged for a shuttle on the open GF180 process. No deadlines for now.
  ]
  #support[
    If successful, we target an actual shared shuttle run (e.g., wafer.space) and think about getting our chip on a PCB.
  ]
]

#beat(
  "Core",
  (1,),
  [M00 Simulation image and lint · M01 Core simulation · M02 ISS co-simulation],
  (
    [What goes in the simulation image, and what it pins.],
    [How the RTL is described and built.],
    [Which open random instruction generator drives the regression.],
  ),
)[The core simulates on any laptop, and a reference model checks every instruction it retires.]

#beat(
  "Interrupts",
  (2,),
  [M03 ACLIC],
  (
    [Does ACLIC replace the existing interrupt support on the CV32E40X, or sit beside it?],
    [How do we verify and test ACLIC support fully (especially given no other public implementations)?],
  ),
)[A timer interrupt arrives, and the core enters its handler through hardware vectoring.]

#beat(
  "SoC",
  (3,),
  [M04 Boot path and memory system · M05 DMA · M06 Peripherals · M07 SoC integration],
  (
    [What a DMA request line means, and when may a channel sample it?],
    [Where our UART comes from, and how does it reach the peripheral bus?],
    [How many DTCM banks the layout can actually route: 2, 4 or 8?],
  ),
)[Memory, DMA and peripherals join the core, and the whole chip boots from flash in simulation.]

#beat(
  "Software",
  (4,),
  [M08 RTOS boot · M09 FPGA bring-up],
  (
    [What does ACLIC support look like in the the RTOS?],
    [Which FPGA board?],
  ),
)[An RTOS (e.g., ThreadX or Zephyr) boot on it, first in simulation, then on a physical FPGA board.]

#beat(
  "Measurement",
  (5,),
  [M10 Latency measurement],
  (
    [What traffic to generate for meaningful measurement?],
    [Where to publish our results (e.g., academic paper)?],
  ),
)[We publish how many cycles a wake takes while DMA fights the core for memory.]

#beat(
  "Layout and sign-off",
  (6, 7),
  [M11 Place and route · M12 Sign-off],
  (
    [What design rule checks (DRC) are they and how do they constrain us?],
    [How will the SRAM macros be placed on the die?],
    [How and when to get it on a shuttle (\$\$\$)?],
  ),
)[The chip is placed, routed and timing-closed, and passes the fab's DRC.]

#let bar(y, label, from, to, start) = grid.cell(
  x: from,
  y: y,
  colspan: to - from + 1,
  box(
    width: 100%,
    height: 0.82cm,
    radius: 3pt,
    fill: if start { accent } else { cline },
    inset: (x: 4pt),
    align(left + horizon, text(
      size: 13pt,
      fill: if start { paper } else { ink },
      weight: if start { 600 } else { 400 },
    )[#label]),
  ),
)

#let row(y, name, ..bars) = (
  grid.cell(x: 0, y: y, align(right + horizon, text(size: 14pt, fill: mute)[#name])),
  ..bars.pos().map(b => bar(y, ..(b + if b.len() < 4 { (false,) } else { () }))),
)

#slide("Work order and dependencies")[
  #grid(
    columns: (2.8cm,) + (1fr,) * 12,
    column-gutter: 4pt,
    row-gutter: 5pt,
    ..row(0, "Core", ("M00", 1, 1, true), ("M01", 2, 2), ("M02 co-sim", 3, 4)),
    ..row(1, "Interrupts", ("M03 ACLIC", 4, 5)),
    ..row(2, "SoC", ("M04 memory", 3, 5), ("M05", 6, 6)),
    ..row(3, "", ("M06 peripherals", 2, 6)),
    ..row(4, "", ("M07 SoC", 7, 7)),
    ..row(5, "Software", ("M08 OS", 8, 8)),
    ..row(6, "", ("M09 FPGA", 9, 10)),
    ..row(7, "Measurement", ("M10 latency", 9, 10)),
    ..row(8, "Layout", ("M11 P&R", 9, 10)),
    ..row(9, "Sign-off", ("M12 sign-off", 11, 12)),
  )
  #v(0.4em)
  #support[
    Peripherals can start as soon as the image exists. The memory system runs beside the
    co-simulation work. Once the operating systems boot, the FPGA, the measurement and the
    layout all can be worked on at the same time. Order follows dependency, not dates.
  ]
]

#slide("Project planning")[
  #grid(
    columns: (1fr, 1fr),
    column-gutter: 1.4cm,
    block[
      #text(size: 28pt, weight: 600)[#text(fill: accent)[◆] Spikes]
      #points(
        size: 22pt,
        [A question, you must research, explore all relevant options, and answer with evidence and suggestions.],
      )
    ],
    block[
      #text(size: 28pt, weight: 600)[#text(fill: accent)[●] Tasks]
      #points(
        size: 22pt,
        [Each focuses on a specific area RTL, tests, CI, ports, etc],
        [Assumes a clear set of tasks.],
        [If not clear, spike it.],
      )
    ],
  )

  #v(0.8em)
  #lead[Spikes are for learning and investigation, tasks are for getting work done.]
]

#slide("Start here")[
  #block(above: 0.2em, below: 1.0em)[
    #set text(size: 40pt, weight: 600, fill: ink)
    #link("https://github.com/riscv-ottawa/craton")[github.com/riscv-ottawa/craton]
  ]

  #let issue(n, title, who) = grid(
    columns: (2.2cm, 1fr, auto),
    column-gutter: 0.5cm,
    align: (left + horizon, left + horizon, right + horizon),
    text(size: 28pt, weight: 600, fill: accent)[\##n], text(size: 24pt)[#title], text(size: 17pt, fill: mute)[#who],
  )

  #stack(
    spacing: 1em,
    issue(9, [SystemVerilog style guide and best practices], [RTL, documentation]),
    issue(10, [Define the simulation image], [containers]),
    issue(11, [How the RTL is described and built], [build systems]),
    issue(12, [Pick a Verilator version, check the UVM testbench], [verification]),
  )

  #support[
    Four open spikes, all in the first milestone. Everything later builds on them. Pick one,
    comment on the issue, and open a pull request with what you find.
  ]
]
