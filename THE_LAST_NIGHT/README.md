# THE LAST NIGHT

Jogo de terror em Roblox (Luau) — "THE LAST NIGHT".

## Visão geral

O jogador acorda em frente a um antigo hospital abandonado (Saint Mary). Ao entrar, a porta se fecha e todas as saídas ficam bloqueadas. É preciso explorar os corredores, encontrar documentos, códigos, chaves, baterias, restaurar a energia, desbloquear o subsolo e escapar antes que a criatura **THE WATCHER** capture todos.

O jogo possui:

- Mapa hospitalar procedural (Recepção, corredores, quartos, sala de cirurgia, necrotório, laboratório secreto, escritório, subsolo, sala de geradores, arquivo médico, túneis e saída de emergência).
- IA do monstro com estados (Patrulha, Investigação, Perseguição, Busca, Desaparecimento, Ataque), usando PathfindingService e percepção de visão/som.
- Eventos de susto aleatórios (portas abrindo sozinhas, luzes piscando, objetos caindo, passos atrás, silhuetas, vozes misteriosas, elevadores, aparições do monstro, sons repentinos).
- Mecânicas de sobrevivência: lanterna com bateria, stamina (corrida), esconderijos (armários), portas trancáveis, interações (E), inventário, chaves e cartas.
- 8 missões sequenciais.
- Multiplayer de 1 a 6 jogadores (lobby, criar, entrar, convite, revive, espectadores).
- 4 finais: Escape, Experimentos Secretos, Origem da Criatura, Loop (tempo esgotado).
- Salvamento com DataStoreService (vitórias, derrotas, tempo, conquistas, XP).
- UI completa (menu, HUD, bateria, stamina, objetivo, inventário, tela de morte/vitória).

## Estrutura de pastas

```
THE_LAST_NIGHT/
├── README.md
├── Configs/
│   └── Config.lua            -> copiar para ReplicatedStorage
├── Modules/
│   ├── EventBus.lua          -> copiar para ReplicatedStorage
│   ├── GameState.lua         -> copiar para ReplicatedStorage
│   └── ClientBus.lua         -> copiar para ReplicatedStorage
├── ServerScripts/
│   ├── InitServer.lua        -> ServerScriptService (Script)
│   ├── LobbyManager.lua      -> ServerScriptService (ModuleScript)
│   ├── MatchManager.lua      -> ServerScriptService (ModuleScript)
│   ├── WorldBuilder.lua      -> ServerScriptService (ModuleScript)
│   ├── MonsterAI.lua         -> ServerScriptService (ModuleScript)
│   ├── ScareEvents.lua       -> ServerScriptService (ModuleScript)
│   ├── AudioManager.lua      -> ServerScriptService (ModuleScript)
│   ├── MissionManager.lua    -> ServerScriptService (ModuleScript)
│   ├── SurvivalSystems.lua   -> ServerScriptService (ModuleScript)
│   └── Persistence.lua      -> ServerScriptService (ModuleScript)
├── ClientScripts/
│   └── InitClient.lua        -> StarterPlayerScripts (Script)
├── UI/
│   ├── MainMenuGui.lua       -> StarterGui (LocalScript)
│   ├── HUDBG.lua             -> StarterGui (LocalScript)
│   ├── DeathScreen.lua       -> StarterGui (LocalScript)
│   └── VictoryScreen.lua     -> StarterGui (LocalScript)
├── Assets/
│   ├── Models/
│   ├── Sounds/
│   ├── Images/
│   └── Animations/
└── Documentation/
```

## Onde colocar cada arquivo no Roblox Studio

1. Crie um novo lugar (place) no Roblox Studio chamado **THE_LAST_NIGHT**.
2. No Explorer, crie as pastas: `ReplicatedStorage`, `ServerScriptService`, `StarterPlayerScripts`, `StarterGui`.
3. Copie os arquivos da estrutura acima conforme a tabela:
   - `Configs/Config.lua`, `Modules/EventBus.lua`, `Modules/GameState.lua`, `Modules/ClientBus.lua` -> **ReplicatedStorage** (cada um como ModuleScript).
   - `ServerScripts/InitServer.lua` -> **ServerScriptService** (como Script).
   - `ServerScripts/LobbyManager.lua`, `MatchManager.lua`, `WorldBuilder.lua`, `MonsterAI.lua`, `ScareEvents.lua`, `AudioManager.lua`, `MissionManager.lua`, `SurvivalSystems.lua`, `Persistence.lua` -> **ServerScriptService** (cada um como ModuleScript).
   - `ClientScripts/InitClient.lua` -> **StarterPlayerScripts** (como Script).
   - `UI/MainMenuGui.lua`, `UI/HUDBG.lua`, `UI/DeathScreen.lua`, `UI/VictoryScreen.lua` -> **StarterGui** (cada um como LocalScript).
4. Execute o jogo (Play) para testar.

## RemoteEvents criados

O `InitServer.lua` cria automaticamente:

- `RE_ServerUpdate` (servidor -> cliente)
- `RE_CreateMatch`, `RE_JoinMatch`, `RE_Invite`, `RE_Leave`, `RE_StartMatch`, `RE_RequestRevive` (cliente -> servidor)

## Assets externos

Os scripts usam áudio e modelos de placeholder (IDs `rbxassetid://...`). Para configurar:

- **Sounds**: coloque os áudios autorizados em `Assets/Sounds` e, no código, substitua os IDs em:
  - `ServerScripts/AudioManager.lua` (tabela `SoundIds`)
  - `ServerScripts/MonsterAI.lua` (tabela `SoundIds`)
  - `ServerScripts/ScareEvents.lua` (IDs usados nos handlers)
- **Models**: o monstro é criado proceduralmente (partes). Para usar um modelo externo, substitua `createMonsterModel` em `ServerScripts/MonsterAI.lua` pela instância do modelo.
- **Images**: usadas na UI (pode ser removido; os TextLabels servem).
- **Animations**: não usadas; o monstro usa movimento direto (Humanoid MoveTo) e pulos simples via CFrame quando necessário.

## Como jogar

- Teclado: **E** interage, **H** esconde (perto de armários/cofres), **F** liga/desliga a lanterna, **Shift** corre (gasta stamina).
- Objetivos aparecem na HUD e na lista de missões.
- A lanterna pisca quando o monstro está perto; a bateria drena quando ligada.
- O monstro persegue jogadores visíveis, investiga ruídos e procura jogadores escondidos.
- Capturado -> tela de derrota; é possível reviver companheiros próximos.

## Salvamento

O `Persistence.lua` usa DataStoreService com a chave `THE_LAST_NIGHT_Profiles`. Os dados salvos: vitórias, derrotas, tempo de sobrevivência, conquistas e XP.

## Finais

- **Escape**: destrancar a porta da saída.
- **Experiments**: coletar os 3 documentos secretos.
- **Origin**: encontrar o documento da origem da criatura.
- **Loop**: tempo esgotado sem resolver (implementado como fallback).

## Problemas conhecidos / personalização

- A geometria do mapa é gerada pelo `WorldBuilder.lua` a partir da lista `rooms`. Para adicionar salas, inclua entradas na tabela `rooms`.
- Os itens são definidos na lista `Items` do `WorldBuilder.lua`.
- Os eventos de susto são sorteados pelo `ScareEvents.lua` a partir de `Config.ScareEvents`.
