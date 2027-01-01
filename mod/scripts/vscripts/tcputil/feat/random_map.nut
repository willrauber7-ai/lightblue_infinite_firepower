global function RandomMap_Init
global function RandomMap
global function ShowCustomTextOnPostmatch

const array<string> MAPS_ALL = [
	"mp_black_water_canal",
	"mp_complex3",
	"mp_crashsite3",
	"mp_drydock",
	"mp_eden",
	"mp_forwardbase_kodai",
	"mp_grave",
	"mp_homestead",
	"mp_thaw",
	"mp_angel_city",
	"mp_colony02",
	"mp_relic02",
	"mp_wargames",
	"mp_glitch",
	"mp_rise" ]

struct{
	array<string> mapPlaylist = []
	string customText = ""
}file

void function RandomMap_Init()
{
	file.mapPlaylist = GetStringArrayFromConVar( "random_map_playlist" )
	if( file.mapPlaylist.len() == 0 )
		return RandomMap( 0 )

	AddCallback_GameStateEnter( eGameState.Postmatch, GameStateEnter_Postmatch )
}

void function ShowCustomTextOnPostmatch( string text )
{
	file.customText = text
}

void function GameStateEnter_Postmatch()
{
	thread RandomMap( GAME_POSTMATCH_LENGTH - 0.1 )
}

void function RandomMap( float waitTime )
{
	int i = 0
	foreach( map in file.mapPlaylist )
	{
		if( GetMapName() == map )
			break
		i++
	}

	if( file.mapPlaylist.len() - 1 == i || file.mapPlaylist.len() == 0 )
	{
		file.mapPlaylist = RandomArrayElem( MAPS_ALL )
		i = 0
	}
	else
		i++

	string map = file.mapPlaylist[i]
	foreach( player in GetPlayerArray() )
		SendHudMessageWithPriority( player, 102, LB_IFP_Translate( player, "Next map: ", "Próximo mapa: " )+ GetMapTitleName( map, player ) +"\n\n\n"+ file.customText, -1, 0.3, < 200, 200, 255 >, < 0.5, 10, 0 > )

	wait waitTime

	StoreStringArrayIntoConVar( file.mapPlaylist, "random_map_playlist" )
	ServerCommand( "map "+ map )
}

array<string> function RandomArrayElem( array<string> a )
{
	array<string> b = a
	array<string> c = []
	while( b.len() > 0 )
	{
		string randElem = b[ RandomInt( b.len() ) ]
		b.removebyvalue( randElem )
		c.append( randElem )
	}
	return c
}

string function GetMapTitleName( string map, entity player )
{
	switch( map )
	{
		case "mp_black_water_canal":
			return LB_IFP_Translate( player, "Black Water Canal", "Canal de Águas Negras" )
		case "mp_angel_city":
			return LB_IFP_Translate( player, "Angel City", "Angel City" )
		case "mp_drydock":
			return LB_IFP_Translate( player, "Drydock", "Doca Seca" )
		case "mp_eden":
			return LB_IFP_Translate( player, "Eden", "Éden" )
		case "mp_colony02":
			return LB_IFP_Translate( player, "Colony", "Colônia" )
		case "mp_relic02":
			return LB_IFP_Translate( player, "Relic", "Relíquia" )
		case "mp_grave":
			return LB_IFP_Translate( player, "Boomtown", "Boomtown" )
		case "mp_thaw":
			return LB_IFP_Translate( player, "Exoplanet", "Exoplaneta" )
		case "mp_glitch":
			return LB_IFP_Translate( player, "Glitch", "Falha" )
		case "mp_homestead":
			return LB_IFP_Translate( player, "Homestead", "Propriedade" )
		case "mp_wargames":
			return LB_IFP_Translate( player, "War Games", "Jogos de Guerra" )
		case "mp_forwardbase_kodai":
			return LB_IFP_Translate( player, "Forwardbase Kodai", "Base Avançada Kodai" )
		case "mp_complex3":
			return LB_IFP_Translate( player, "Complex", "Complexo" )
		case "mp_rise":
			return LB_IFP_Translate( player, "Rise", "Ascensão" )
		case "mp_crashsite3":
			return LB_IFP_Translate( player, "Crash Site", "Local da Queda" )
	}
	return "UNKNOWN"
}