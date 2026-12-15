# Assets

Os assets opcionais do jogo THE LAST NIGHT ficam nesta pasta.

## Sounds
Coloque os áudios autorizados (música de suspense, ventilação, passos, respiração do monstro, batimentos, sons de objetos caindo, etc.) em `Assets/Sounds`.

IDs de referência nos scripts:
- `ServerScripts/AudioManager.lua` → tabela `SoundIds`
- `ServerScripts/MonsterAI.lua` → tabela `SoundIds`
- `ServerScripts/ScareEvents.lua` → IDs inline (`rbxassetid://...`)

## Models
O monstro é procedural (partes). Para usar um modelo 3D externo, substitua `createMonsterModel` em `ServerScripts/MonsterAI.lua` pela instância do modelo importado.

## Images
Não são obrigatórios; a UI usa TextLabels.

## Animations
Não são obrigatórias; o monstro usa movimento direto (Humanoid MoveTo).
