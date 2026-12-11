# Notice: modified Sodium shaders

The files in `src/main/resources/assets/sodium/shaders/blocks/` are modified copies of
shaders from **Sodium 0.9.3 for Minecraft 26.3** (https://github.com/CaffeineMC/sodium),
licensed under the PolyForm Shield License 1.0.0
(https://polyformproject.org/licenses/shield/1.0.0).

Required Notice: Copyright (c) JellySquid and the Sodium contributors (CaffeineMC).

Changes: a block-light varying was added to the vertex shader, and the fragment shader
writes alpha = 0.5 on glowing pixels so the GlowBloom post effect can find them.
These overrides match Sodium 0.9.3 only. If you update Sodium, delete these two files
(or regenerate them for the new version), otherwise terrain rendering may break.
