# Werewolf Game - Godot Edition

A complete Godot 4.2 implementation of the Werewolf Game Web Application. This project replicates all functionality from the React version, including profile management, game creation, round-by-round gameplay, and data persistence.

## Features

- **Three-Panel Layout:**
  - **Left Panel:** Past game logs with detailed JSON view
  - **Center Panel:** Game control and live gameplay interface
  - **Right Panel:** Player profiles management

- **Game Management:**
  - Start new games with customizable player selection
  - Continue saved games from any round
  - Automatic role assignment (Werewolf, Villager, Seer, Guard)
  - Round-by-round gameplay with speeches, voting, and night actions

- **Player Profiles:**
  - Create and manage human and AI player profiles
  - Track win/loss statistics
  - View detailed profile information

- **Data Persistence:**
  - All data stored in user data directory
  - Game logs preserved across sessions
  - Profile statistics automatically updated

## Requirements

- Godot Engine 4.2 or later

## Getting Started

1. **Open the Project:**
   - Launch Godot Engine
   - Click "Import" and select the `project.godot` file
   - Or open Godot and navigate to the `werewolf_game` folder

2. **Run the Project:**
   - Press F5 or click the "Play" button
   - The game will launch in a new window

## Usage

### Creating Player Profiles

1. In the right panel, click "+ Add Profile"
2. Enter a name and select the type (Human or AI)
3. Click "Add Profile"

Profiles are automatically assigned IDs:
- Human profiles: H1, H2, H3, ...
- AI profiles: L1, L2, L3, ...

### Starting a New Game

1. In the center panel, click "New Game"
2. Select at least 5 players from the list
3. Click "Start Game"
4. Roles are automatically assigned based on player count:
   - 5-6 players: 1 Werewolf, 1 Seer, 1 Guard, rest Villagers
   - 7+ players: 2 Werewolves, 1 Seer, 1 Guard, rest Villagers

### Playing a Game

1. **Discussion Phase:**
   - Players speak in order
   - Human players: Type their speech and click "Submit"
   - AI players: Click "Generate Response" (simulated) or wait for auto-generation
   - Timer shows remaining time for each turn (60 seconds)

2. **Voting Phase:**
   - Each player votes to eliminate someone
   - For AI players, click "Auto-fill AI Votes" to generate votes
   - Review and adjust votes as needed
   - Click "Submit Votes" to proceed

3. **Night Actions:**
   - Werewolves select a victim
   - Seer inspects a player
   - Guard protects a player
   - Click "Confirm Night Actions"

4. **Round Completion:**
   - Game automatically advances to next round
   - Eliminated players are removed from subsequent rounds
   - Win conditions are checked after each elimination

### Continuing a Saved Game

1. Click "Continue Game" in the center panel
2. Select a past game from the dropdown
3. Choose the round number to resume from
4. Click "Continue Game"
5. The game state is loaded with all previous rounds' data

### Viewing Game Logs

1. In the left panel, click on any past game
2. View the detailed JSON log showing:
   - Players and roles
   - All rounds with speeches, votes, eliminations
   - Night actions
   - Final outcome

## Game Rules

- **Win Conditions:**
  - Villagers win when all Werewolves are eliminated
  - Werewolves win when they equal or outnumber villagers

- **Roles:**
  - **Werewolf:** Kills a player each night
  - **Villager:** No special abilities, votes during day
  - **Seer:** Can inspect a player each night to learn their role
  - **Guard:** Can protect a player each night from werewolf attacks

## Project Structure

```
werewolf_game/
├── project.godot          # Main project configuration
├── scenes/
│   ├── Main.tscn          # Main scene with three-panel layout
│   └── ui/                # All UI scenes
│       ├── PastGamesPanel.tscn
│       ├── GameControlPanel.tscn
│       ├── ProfilesPanel.tscn
│       ├── NewGameForm.tscn
│       ├── ContinueGameForm.tscn
│       ├── RoundView.tscn
│       ├── SpeechTurn.tscn
│       ├── VotePanel.tscn
│       ├── NightActionsForm.tscn
│       ├── GameEnd.tscn
│       └── ... (other UI components)
├── scripts/
│   ├── GameManager.gd     # Global state management (autoload)
│   ├── Main.gd
│   └── ui/                # UI component scripts
│       ├── PastGamesPanel.gd
│       ├── GameControlPanel.gd
│       ├── ProfilesPanel.gd
│       └── ... (other UI scripts)
└── icon.svg               # Project icon
```

## AI Integration

The project includes placeholder functions for LLM API integration:

### Speech Generation
**Location:** `scripts/ui/SpeechTurn.gd` - `_on_generate()` function

Currently simulates AI responses. To integrate with an actual LLM API:

```gdscript
func _on_generate():
    generate_button.disabled = true
    speech_input.placeholder_text = "Generating AI response..."
    
    # Replace with actual API call
    var http_request = HTTPRequest.new()
    add_child(http_request)
    http_request.request_completed.connect(_on_speech_response)
    
    var body = JSON.stringify({
        "gameId": GameManager.current_game.gameId,
        "playerId": player_data.id,
        "round": GameManager.current_game.currentRound,
        "previousSpeeches": current_round_data.speeches
    })
    
    var error = http_request.request("https://your-api.com/generate-speech", 
                                     ["Content-Type: application/json"], 
                                     HTTPClient.METHOD_POST, 
                                     body)
```

### Vote Generation
**Location:** `scripts/ui/VotePanel.gd` - `_on_auto_fill_ai()` function

Similar integration pattern for vote decisions.

## Data Persistence

Game data is saved to:
- **Location:** `user://werewolf_save.json`
- **Format:** JSON with profiles and past games
- **Automatic:** Saves after profile changes and game completion

## Technical Details

### State Management

The `GameManager` singleton (autoload) manages all global state:
- `profiles`: Array of player profiles
- `past_games`: Array of completed game logs
- `current_game`: Current game in progress
- `selected_game_log`: Currently viewed game log
- `selected_profile`: Currently viewed profile

### Signals

The GameManager uses signals to notify UI components of state changes:
- `profiles_changed`
- `past_games_changed`
- `current_game_changed`
- `selected_game_log_changed`
- `selected_profile_changed`

## Differences from React Version

1. **UI Framework:** Uses Godot's Control nodes instead of React components
2. **State Management:** Uses Godot's autoload singleton instead of React Context
3. **Data Persistence:** Uses Godot's FileAccess API instead of localStorage
4. **Styling:** Uses Godot's theme system and StyleBox resources

## Customization

The project is designed to be extensible:
- Add new roles by modifying role assignment in `NewGameForm.gd`
- Adjust win conditions in `RoundView.gd`
- Customize UI styling by modifying theme resources
- Add new game modes by extending `GameManager.gd`

## License

This project is open source and available for educational and research purposes.

