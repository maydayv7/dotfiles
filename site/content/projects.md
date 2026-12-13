+++
title = "My Projects"

[extra]
skip-meta = true
github = true

[[extra.projects]]
name = "Dotfiles"
repo = "maydayv7/dotfiles"
description = """
My declarative, hermetic, reproducible, automated, extensible, multi-PC NixOS Configuration and `dotfiles`, which also contains the source code for building and deploying this very Website."""
series = "NixOS Desktop"

[[extra.projects]]
name = "CreekUI"
repo = "maydayv7/creek"
description = """
CreekUI is a lightweight, intent-driven mobile image editor designed to shift the creative workflow from manual pixel manipulation to semantic, AI-assisted design."""
tools = ["Flutter", "Kotlin", "Python"]

[[extra.projects]]
name = "Demeter"
repo = "maydayv7/demeter"
description = """
Demeter is a fully autonomous, multi-agent AI system for precision hydroponic farm management.
It combines computer vision, reinforcement learning, LLM-based reasoning, and a physics-based digital
twin to monitor, analyze, and act on crop environments 24/7 without human intervention."""
tools = ["LangGraph", "Azure OpenAI", "PyTorch", "FastAPI", "React", "Qdrant"]

[[extra.projects]]
name = "Matiru"
repo = "maydayv7/matiru"
description = """
Matiru is a blockchain-powered agriculture supply chain platform that records every stage of the produce lifecycle - from the farmer to the consumer.
It ensures transparency in pricing, quality, and origin, empowering all stakeholders and building consumer trust."""
tools = ["React Native", "NodeJS", "Hyperledger Fabric"]

[[extra.projects]]
name = "XIIRegexBuilder"
repo = "maydayv7/xiiregexbuilder"
description = """
XIIRegexBuilder is an FPGA-accelerated regular expression matching engine that compiles regex patterns into parallel, one-hot encoded hardware FSMs to parse streaming text
at line-rate.
It features a custom 32-bit soft-processor core designed specifically for NFA traversal, enabling dynamic runtime regex updates without requiring FPGA re-synthesis."""
tools = ["Verilog", "C++", "Python"]

[[extra.projects]]
name = "Dicons"
repo = "maydayv7/dicons"
description = """
`dicons` is a desktop icon manager for Wayland compositors that support layer shell, including Hyprland and Sway.
Features include drag-and-drop file management, image and document thumbnails, and desktop mirroring across multiple monitors."""
tools = ["C++", "GTK4", "GTK4 Layer Shell"]
+++

{% for project in page.extra.projects %}

# [{{ project.name }} ](https://github.com/{{ project.repo }})

{{ project.description }}{% if project.series %}
You can follow along with my <a href="{{ get_taxonomy_url(kind="series", term=project.series) }}">{{ project.series }}</a> Series.{% endif %}

{% if project.tools %}
Built with **{{ project.tools | join(sep="**, **") }}**
{% endif %}

{{ <github repo={project.repo} /> }}

{% endfor %}
