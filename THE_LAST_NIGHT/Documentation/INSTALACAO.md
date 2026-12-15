# Instalação e configuração

## 1. Criar o lugar

No Roblox Studio: **File > New > Baseplate** (ou qualquer template). Nomeie o lugar como **THE_LAST_NIGHT**.

## 2. Pastas no Explorer

Criar as seguintes pastas dentro do lugar:

- `ReplicatedStorage`
- `ServerScriptService`
- `StarterPlayerScripts`
- `StarterGui`

## 3. Copiar os arquivos

Copie da pasta `C:\Users\Dell\Documents\OpenCode\THE_LAST_NIGHT`:

Para o `ReplicatedStorage` (cada um como ModuleScript):

- `Configs/Config.lua`
- `Modules/EventBus.lua`
- `Modules/GameState.lua`
- `Modules/ClientBus.lua`

Para o `ServerScriptService`:

- `ServerScripts/InitServer.lua` (como **Script**)
- `ServerScripts/LobbyManager.lua`
- `ServerScripts/MatchManager.lua`
- `ServerScripts/WorldBuilder.lua`
- `ServerScripts/MonsterAI.lua`
- `ServerScripts/ScareEvents.lua`
- `ServerScripts/AudioManager.lua`
- `ServerScripts/MissionManager.lua`
- `ServerScripts/SurvivalSystems.lua`
- `ServerScripts/Persistence.lua`

Para o `StarterPlayerScripts`:

- `ClientScripts/InitClient.lua` (como **Script**)

Para o `StarterGui`:

- `UI/MainMenuGui.lua`
- `UI/HUDBG.lua`
- `UI/DeathScreen.lua`
- `UI/VictoryScreen.lua`

Cada arquivo de `UI/` deve ser colocado como **LocalScript**.

## 4. Configurar áudio e modelos (opcional)

Os scripts usam IDs de áudio no formato `rbxassetid://...`. Para configurá-los:

1. Coloque os áudios autorizados em `Assets/Sounds` no projeto.
2. Abra os arquivos:
   - `ServerScripts/AudioManager.lua` (tabela `SoundIds`)
   - `ServerScripts/MonsterAI.lua` (tabela `SoundIds`)
   - `ServerScripts/ScareEvents.lua` (IDs usados nos handlers)
3. Substitua cada ID pelo ID do áudio importado (copie o ID no campo **Sound ID** ao importar o áudio no Roblox).

O monstro é criado proceduralmente (partes). Para usar um modelo externo, substitua a função `createMonsterModel` em `ServerScripts/MonsterAI.lua`.

## 5. Executar

Clique em **Play**. O menu principal aparece. Use:

- **JOGAR** → cria uma partida pública.
- **MULTIPLAYER** → também cria/junta a uma partida (use convites pelo código).
- Controles: **E** interage, **H** esconde perto de armários/cofres, **F** liga/desliga a lanterna, **Shift** corre (gasta stamina).
