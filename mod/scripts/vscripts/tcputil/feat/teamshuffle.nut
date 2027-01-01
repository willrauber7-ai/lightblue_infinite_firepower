untyped
global function TeamShuffle_Init

const array<string> SHUFFLE_DISABLED_GAMEMODES = ["private_match", "lts", "cp", "fw", "at"] // gamemodes that can't update it's team-colored rui shouldn't have shuffle
const array<string> SWITCH_DISABLED_GAMEMODES = ["private_match", "lts", "cp", "fw", "at"] // gamemodes that can't update it's team-colored rui shouldn't have shuffle
const array<string> DISABLED_MAPS = ["mp_lobby"]

const array<string> MANUAL_SWITCH_COMMANDS =
[
	"switch"
	"Switch"
	"SWITCH"
]

const int BALANCE_ALLOWED_TEAM_DIFFERENCE = 1
const bool BALANCE_ON_DEATH = true

const string ANSI_COLOR_ERROR = "\x1b[38;5;196m"
const string ANSI_COLOR_TEAM = "\x1b[38;5;81m"
const string ANSI_COLOR_ENEMY = "\x1b[38;5;208m"

struct
{
	bool hasShuffled = false
	float unBalanceTime = -1
} file

void function TeamShuffle_Init()
{
	AddCallback_GameStateEnter( eGameState.Prematch, ShuffleTeams )
	AddCallback_GameStateEnter( eGameState.Postmatch, GameStateEnter_Postmatch )
	AddCallback_GameStateEnter( eGameState.Playing, OnPlaying )
	AddCallback_OnClientDisconnected( CheckPlayerDisconnect )
	if ( BALANCE_ON_DEATH )
		AddCallback_OnPlayerKilled( CheckTeamBalance )

	// manual team switch
	foreach ( string command in MANUAL_SWITCH_COMMANDS )
	{
		AddClientCommandCallback( command, CC_TrySwitchTeam )
		AddChatCommandCallback( "!"+ command, CC_TrySwitchTeam )
		AddChatCommandCallback( "！"+ command, CC_TrySwitchTeam )
	}
}

void function OnPlaying()
{
	thread CheckTeamNumber_Threaded()
}

void function CheckTeamNumber_Threaded()
{
	for( ;; )
	{
		// Check if difference is smaller than 2 ( dont balance when it is 0 or 1 )
		int imcTeamSize = GetPlayerArrayOfTeam( TEAM_IMC ).len()
		int mltTeamSize = GetPlayerArrayOfTeam( TEAM_MILITIA ).len()
		if( abs ( imcTeamSize - mltTeamSize ) <= BALANCE_ALLOWED_TEAM_DIFFERENCE )
			return

		int weakTeam = imcTeamSize > mltTeamSize ? TEAM_MILITIA : TEAM_IMC
		foreach ( entity player in GetPlayerArrayOfTeam( GetOtherTeam( weakTeam ) ) )
			Chat_ServerPrivateMessage( player, ANSI_COLOR_ENEMY + LB_IFP_Translate( player, "Teams are unbalanced. Type !switch to switch teams.", "As equipes estão desequilibradas. Digite !switch para trocar de equipe." ), false )
		wait 30
	}
}

bool function CC_TrySwitchTeam( entity player, array<string> args )
{
	// Check if the gamemode or map are on the blacklist
	bool gamemodeDisable = SWITCH_DISABLED_GAMEMODES.contains(GAMETYPE) || IsFFAGame();
	bool mapDisable = DISABLED_MAPS.contains(GetMapName());

	// Blacklist guards

	if ( mapDisable )
	{
		Chat_ServerPrivateMessage( player, ANSI_COLOR_ERROR + LB_IFP_Translate( player, "Team switching is unavailable on this map", "Não é possível trocar de equipe neste mapa" ), false ) // chathook has been fucked up
		return true
	}

	if ( player.isSpawning )
	{
		Chat_ServerPrivateMessage( player, ANSI_COLOR_ERROR + LB_IFP_Translate( player, "You cannot switch teams while respawning as a Titan", "Não é possível trocar de equipe enquanto renasce como Titã" ), false ) // chathook has been fucked up
		return true
	}

	if ( player.GetParent() )
	{
		Chat_ServerPrivateMessage( player, ANSI_COLOR_ERROR + LB_IFP_Translate( player, "You cannot switch teams while attached to a parent entity", "Não é possível trocar de equipe enquanto estiver preso a outra entidade" ), false ) // chathook has been fucked up
		return true
	}

	if ( GetPlayerArray().len() == 1 )
	{
		Chat_ServerPrivateMessage( player, ANSI_COLOR_ERROR + LB_IFP_Translate( player, "Not enough players to switch teams", "Não há jogadores suficientes para trocar de equipe" ), false ) // chathook has been fucked up
		return true
	}

	// Check if difference is smaller than 2 ( dont balance when it is 0 or 1 )
	if( abs ( GetPlayerArrayOfTeam( TEAM_IMC ).len() - GetPlayerArrayOfTeam( TEAM_MILITIA ).len() ) <= BALANCE_ALLOWED_TEAM_DIFFERENCE )
	{
		Chat_ServerPrivateMessage( player, ANSI_COLOR_ERROR + LB_IFP_Translate( player, "Teams are balanced; you cannot switch teams", "As equipes estão equilibradas; não é possível trocar de equipe" ), false ) // chathook has been fucked up
		return true
	}

	if ( gamemodeDisable )
	{
		if( !( "lastEnterSwitchCommandTime" in player.s ) )
			player.s.lastEnterSwitchCommandTime <- -100
		if( player.s.lastEnterSwitchCommandTime + 6.0 < Time() )
		{
			player.s.lastEnterSwitchCommandTime = Time()
			Chat_ServerPrivateMessage( player, ANSI_COLOR_ERROR + LB_IFP_Translate( player, "Warning! Switching teams now may display incorrect allies/enemies on the HUD scoreboard (not the Tab scoreboard). Type the command again to force the switch.", "Atenção! Trocar de equipe agora pode exibir aliados e inimigos incorretamente no placar do HUD (não afeta o placar da tecla Tab). Digite o comando novamente para forçar a troca." ), false ) // chathook has been fucked up
			return true
		}
	}

	if( !IsAlive( player ) )
	{
		PlayerTrySwitchTeam( player, true ) // we fix respawn
		Chat_ServerPrivateMessage( player, ANSI_COLOR_TEAM + LB_IFP_Translate( player, "Team switched", "Equipe trocada" ), false )
		return true
	}
	PlayerTrySwitchTeam( player, true ) // we fix respawn
	Chat_ServerPrivateMessage( player, ANSI_COLOR_TEAM + LB_IFP_Translate( player, "Team switched; this death will not reset your killstreak", "Equipe trocada; esta morte não reiniciará sua sequência de abates" ), false )
	player.s.DontRestore <- true

	return true
}

void function CheckPlayerDisconnect( entity player )
{
	// since this player may not being destroyed, should do a new check here
	bool playerStillValid = IsValid( player )
	int team = -1
	if ( playerStillValid )
		team = player.GetTeam()
	// Check if the gamemode or map are on the blacklist
	bool gamemodeDisable = SWITCH_DISABLED_GAMEMODES.contains(GAMETYPE) || IsFFAGame()
	bool mapDisable = DISABLED_MAPS.contains(GetMapName())

	// Blacklist guards
//	if ( gamemodeDisable )
//		return

	if ( mapDisable )
		return

	if ( GetPlayerArray().len() == 1 )
		return

	// Check if difference is smaller than 2 ( dont balance when it is 0 or 1 )
	int imcTeamSize = GetPlayerArrayOfTeam( TEAM_IMC ).len()
	int mltTeamSize = GetPlayerArrayOfTeam( TEAM_MILITIA ).len()
	if ( playerStillValid ) // disconnecting player still valid
	{
		// do reduced teamsize
		if ( team == TEAM_IMC )
			imcTeamSize -= 1
		if ( team == TEAM_MILITIA )
			mltTeamSize -= 1
	}
	if( abs ( imcTeamSize - mltTeamSize ) <= BALANCE_ALLOWED_TEAM_DIFFERENCE )
		return

	if( file.unBalanceTime == -1 )
		file.unBalanceTime = Time()

	int weakTeam = imcTeamSize > mltTeamSize ? TEAM_MILITIA : TEAM_IMC
	foreach ( entity player in GetPlayerArrayOfTeam( GetOtherTeam( weakTeam ) ) )
		Chat_ServerPrivateMessage( player, ANSI_COLOR_ENEMY + LB_IFP_Translate( player, "Teams are unbalanced. Type !switch to switch teams.", "As equipes estão desequilibradas. Digite !switch para trocar de equipe." ), false )
}

void function GameStateEnter_Postmatch()
{
	thread ShuffleTeams_Waiting()
}
void function ShuffleTeams_Waiting()
{
	wait GAME_POSTMATCH_LENGTH - 0.2
	file.hasShuffled = false
	TeamShuffleThink()
}

void function ShuffleTeams()
{
	bool gamemodeDisable = SWITCH_DISABLED_GAMEMODES.contains(GAMETYPE) || IsFFAGame()
	bool mapDisable = DISABLED_MAPS.contains(GetMapName())

	// Blacklist guards
	if ( gamemodeDisable )
		return

	if ( mapDisable )
		return

	TeamShuffleThink()
}

void function TeamShuffleThink()
{
	if( file.hasShuffled )
		return
 	if ( GetPlayerArray().len() == 0 )
		return

	// Set team to TEAM_UNASSIGNED
	foreach ( player in GetPlayerArray() )
		SetTeam ( player, TEAM_UNASSIGNED )

	int maxTeamSize = GetPlayerArray().len() / 2

	// Assign teams
	foreach ( player in GetPlayerArray() )
	{
		if( !IsValid( player ) )
			continue

		// Get random team
		int team = RandomIntRange( TEAM_IMC, TEAM_MILITIA + 1 )
		// Gueard for team size
		if ( GetPlayerArrayOfTeam( team ).len() >= maxTeamSize )
		{
			SetTeam( player, GetOtherTeam( team ) )
				continue
		}
	//
		SetTeam( player, team )
	}
	FixShuffle()
	file.hasShuffled = true
}

void function FixShuffle()
{
	int mltTeamSize = GetPlayerArrayOfTeam( TEAM_MILITIA ).len()
	int imcTeamSize = GetPlayerArrayOfTeam( TEAM_IMC ).len()
	int teamSizeDifference = abs( mltTeamSize - imcTeamSize )
	if( teamSizeDifference <= BALANCE_ALLOWED_TEAM_DIFFERENCE )
		return

	if ( GetPlayerArray().len() == 1 )
		return

	int timeShouldBeDone = teamSizeDifference - BALANCE_ALLOWED_TEAM_DIFFERENCE
	int largerTeam = imcTeamSize > mltTeamSize ? TEAM_IMC : TEAM_MILITIA
	array<entity> largerTeamPlayers = GetPlayerArrayOfTeam( largerTeam )

	int largerTeamIndex = 0
	entity poorGuy
	int oldTeam
	// fix shuffle is done before match start, no need to use PlayerTrySwitchTeam()
	for( int i = 0; i < timeShouldBeDone; i++ )
	{
		poorGuy = largerTeamPlayers[ largerTeamIndex ]
		largerTeamIndex += 1

		int oldTeam = poorGuy.GetTeam()
		SetTeam( poorGuy, GetOtherTeam( largerTeam ) )
	}
}

void function RespawnAsPilotInAfterFrame( entity poorGuy )
{
	WaitFrame()
	if( IsValid( poorGuy ) )
		if( !IsAlive( poorGuy ) )
			RespawnAsPilot( poorGuy )
}

void function CheckTeamBalance( entity victim, entity attacker, var damageInfo )
{
	if( file.unBalanceTime + 90 > Time() )
		return
	// general check
	if ( !CanChangeTeam() )
		return

	// Compare victims teams size
	if ( GetPlayerArrayOfTeam( victim.GetTeam() ).len() < GetPlayerArrayOfTeam( GetOtherTeam( victim.GetTeam() ) ).len() )
		return


	// We passed all checks, balance the teams
	PlayerTrySwitchTeam( victim )
	Chat_ServerPrivateMessage( victim, ANSI_COLOR_TEAM + LB_IFP_Translate( victim, "You have been reassigned due to unbalanced teams", "Você foi realocado devido ao desequilíbrio das equipes" ), false )
}

bool function CanChangeTeam()
{
	// Check if the gamemode or map are on the blacklist
	bool gamemodeDisable = SWITCH_DISABLED_GAMEMODES.contains(GAMETYPE) || IsFFAGame();
	bool mapDisable = DISABLED_MAPS.contains(GetMapName());

	// Blacklist guards
	if ( gamemodeDisable )
		return false

	if ( mapDisable )
		return false

	// Check if difference is smaller than 2 ( dont balance when it is 0 or 1 )
	// May be too aggresive ??
	if( abs ( GetPlayerArrayOfTeam( TEAM_IMC ).len() - GetPlayerArrayOfTeam( TEAM_MILITIA ).len() ) <= BALANCE_ALLOWED_TEAM_DIFFERENCE )
		return false

	if ( GetPlayerArray().len() == 1 )
		return false

	return true
}

// main utility
bool function PlayerTrySwitchTeam( entity player, bool fixRespawn = false )
{
	//string playerFaction = GetFactionChoice( player )
	//string enemyFaction = GetEnemyFaction( player )

	int oldTeam = player.GetTeam()
	SetTeam( player, GetOtherTeam( player.GetTeam() ) )
	//NotifyClientsOfTeamChange( player, oldTeam, player.GetTeam() )

	if( IsAlive( player ) ) // poor guy
	{
		player.Die( null, null, { damageSourceId = eDamageSourceId.team_switch } ) // better
		if ( player.GetPlayerGameStat( PGS_DEATHS ) >= 1 ) // reduce the death count
			player.AddToPlayerGameStat( PGS_DEATHS, -1 )
	}

	if( fixRespawn && !RespawnsEnabled() ) // do need respawn the guy if respawnsdisabled
		thread RespawnAsPilotInAfterFrame( player )

	// re-assign faction
	//player.SetPersistentVar( "factionChoice", enemyFaction )
	//player.SetPersistentVar( "enemyFaction", playerFaction )

	// change pet titan's team
	entity titan = player.GetPetTitan()
	if ( IsValid( titan ) )
		SetTeam( titan, player.GetTeam() )
	// destroy all leeched npcs so server won't crash on next leeching
	foreach ( entity npc in GetLeechedEnts( player ) )
		npc.Die()

	if ( !CanChangeTeam() )
		file.unBalanceTime = -1

	return true
}
