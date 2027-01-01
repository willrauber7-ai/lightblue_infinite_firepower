global function Vote_SkipMatch_Init
global function VoteToSkipMatch

struct{
	bool hasVoted = false
	bool onVote = false
	int voteId = -1
}file

void function Vote_SkipMatch_Init()
{
	AddCallback_GameStateEnter( eGameState.Playing, VoteToSkipMatch )
	AddChatCommandCallback( "!skip", StartNewSkipMatchVoteEvemt )
	AddChatCommandCallback( "！skip", StartNewSkipMatchVoteEvemt )
	AddChatCommandCallback( "!sy", SkipMatchOnVoteYes )
	AddChatCommandCallback( "！sy", SkipMatchOnVoteYes )
	AddChatCommandCallback( "!sn", SkipMatchOnVoteNo )
	AddChatCommandCallback( "！sn", SkipMatchOnVoteNo )
}

bool function SkipMatchOnVoteYes( entity player, array<string> args )
{
	return SkipMatchOnVote( player, "y" )
}

bool function SkipMatchOnVoteNo( entity player, array<string> args )
{
	return SkipMatchOnVote( player, "n" )
}

bool function SkipMatchOnVote( entity player, string vote )
{
	if( !HasVoteEvent( file.voteId ) )
		return false

	return GetVoteEvent( file.voteId ).onVoteFunc( GetVoteEvent( file.voteId ), player, vote )
}

bool function StartNewSkipMatchVoteEvemt( entity player, array<string> args )
{
	if( file.onVote )
	{
		Chat_ServerPrivateMessage( player, LB_IFP_Translate( player, "\x1b[31mA vote to skip this match already exists!", "\x1b[31mJá existe uma votação para pular esta partida!" ), false, false )
		return true
	}
	file.hasVoted = true
	file.onVote = true

	VoteEventStruct voteEvent
	voteEvent.voteReleaseFunc = Vote_OnRelease
	voteEvent.onVoteFunc = Vote_OnVoteFunc
	voteEvent.voteEndFunc = Vote_OnEndFunc
	voteEvent.callbackFunc = SkipMatch
	voteEvent.voteName = "\x1b[94mSkip this match?"
	voteEvent.endTime = Time() + 60.0
	voteEvent.s.ownerName <- player.GetPlayerName()
	file.voteId = StartNewVoteEvent( voteEvent )
	Chat_ServerPrivateMessage( player, LB_IFP_Translate( player, "\x1b[33mTip: you started a vote but have not voted. Use the command to vote once.", "\x1b[33mDica: você iniciou uma votação, mas ainda não votou. Use o comando para votar uma vez." ), false, false )
	return false
}

void function VoteToSkipMatch()
{
	if( file.hasVoted || file.onVote )
		return
	file.hasVoted = true
	file.onVote = true

	VoteEventStruct voteEvent
	voteEvent.voteReleaseFunc = Vote_OnRelease
	voteEvent.onVoteFunc = Vote_OnVoteFunc
	voteEvent.voteEndFunc = Vote_OnEndFunc
	voteEvent.callbackFunc = SkipMatch
	voteEvent.voteName = "\x1b[94mSkip this match?"
	voteEvent.endTime = Time() + 60.0
	file.voteId = StartNewVoteEvent( voteEvent )
}

void function Vote_OnRelease( VoteEventStruct voteEvent )
{
	string name = "System"
	if( "ownerName" in voteEvent.s )
		name = expect string( voteEvent.s.ownerName )
	foreach( ent in GetPlayerArray() )
		Chat_ServerPrivateMessage( ent, "\n\x1b[36m"+ ( ("ownerName" in voteEvent.s) ? name : LB_IFP_Translate( ent, name, "Sistema" ) ) +LB_IFP_Translate( ent, " \x1b[32mstarted a vote! Vote name: \x1b[36m", " \x1b[32miniciou uma votação! Nome da votação: \x1b[36m" )+ LB_IFP_LocalizedName( ent, voteEvent.voteName ), false, false )
	foreach( ent in GetPlayerArray() )
		Chat_ServerPrivateMessage( ent, LB_IFP_Translate( ent, "\x1b[32mType \x1b[36m!sy \x1b[32mto vote Yes\nType \x1b[36m!sn \x1b[32mto vote No", "\x1b[32mDigite \x1b[36m!sy \x1b[32mpara votar Sim\nDigite \x1b[36m!sn \x1b[32mpara votar Não" ), false, false )
}

void function Vote_OnEndFunc( VoteEventStruct voteEvent )
{
	if( voteEvent.endCode == eVoteEndCode.timeout )
		foreach( ent in GetPlayerArray() )
			Chat_ServerPrivateMessage( ent, LB_IFP_Translate( ent, "\n\x1b[32mCurrent tally for \x1b[36m", "\n\x1b[32mContagem atual de \x1b[36m" )+ LB_IFP_LocalizedName( ent, voteEvent.voteName ) +LB_IFP_Translate( ent, "\x1b[32m:\n\x1b[36mYes ", "\x1b[32m:\n\x1b[36mSim " )+ voteEvent.voteYesCount +" / "+ voteEvent.voteNoCount +LB_IFP_Translate( ent, " No", " Não" ), false, false )
	string voteEndText = "\x1b[33mVoting has ended! Result: "
	int yes = voteEvent.voteYesCount
	int no = voteEvent.voteNoCount
	bool vote = false
	if( yes == no )
		voteEndText += "\x1b[36mTie; treated as a No majority"
	else if( yes > no )
	{
		voteEndText += "\x1b[36mYes majority"
		if( yes <= float( GetPlayerArray().len() ) * 0.2 )
			voteEndText += ", but the required minimum Yes votes was not reached; treated as a No majority"
		else
			vote = true

	}
	else
		voteEndText += "\x1b[36mNo majority"
	foreach( ent in GetPlayerArray() )
		Chat_ServerPrivateMessage( ent, LB_IFP_LocalizedName( ent, voteEndText ), false, false )

	file.voteId = -1

	voteEvent.callbackFunc( vote )
}

bool function Vote_OnVoteFunc( VoteEventStruct voteEvent, entity player, string vote )
{
	if( ![ "y", "n" ].contains( vote ) )
	{
		Chat_ServerPrivateMessage( player, LB_IFP_Translate( player, "\x1b[31mInvalid voting option; check capitalization!", "\x1b[31mOpção de voto inválida; verifique maiúsculas e minúsculas!" ), false, false )
		Vote_ShowList( player )
		return true
	}

	if( voteEvent.hasVotedPlayers.contains( player.GetUID() ) )
	{
		Chat_ServerPrivateMessage( player, LB_IFP_Translate( player, "\x1b[31mYou have already voted!", "\x1b[31mVocê já votou!" ), false, false )
		return true
	}

	voteEvent.hasVotedPlayers.append( player.GetUID() )
	if( vote == "y" )
		voteEvent.voteYesCount += 1
	else
		voteEvent.voteNoCount += 1

	foreach( ent in GetPlayerArray() )
		Chat_ServerPrivateMessage( ent, LB_IFP_Translate( ent, "\n\x1b[32mCurrent tally for \x1b[36m", "\n\x1b[32mContagem atual de \x1b[36m" )+ LB_IFP_LocalizedName( ent, voteEvent.voteName ) +LB_IFP_Translate( ent, "\x1b[32m:\n\x1b[36mYes ", "\x1b[32m:\n\x1b[36mSim " )+ voteEvent.voteYesCount +" / "+ voteEvent.voteNoCount +LB_IFP_Translate( ent, " No", " Não" ), false, false )
	if( Vote_ShouldEarlyEnd( voteEvent ) )
	{
		EndVoteEvent( voteEvent, eVoteEndCode.complete )
		return false
	}

	foreach( ent in GetPlayerArray() )
		Chat_ServerPrivateMessage( ent, LB_IFP_Translate( ent, "\x1b[32mType \x1b[36m!sy \x1b[32mto vote Yes\nType \x1b[36m!sn \x1b[32mto vote No\n\x1b[35mNote: failure to vote counts as abstention. Vote No if you do not want to skip the match.", "\x1b[32mDigite \x1b[36m!sy \x1b[32mpara votar Sim\nDigite \x1b[36m!sn \x1b[32mpara votar Não\n\x1b[35mAtenção: não votar conta como abstenção. Vote Não se não deseja pular a partida." ), false, false )
	return false
}

void function SkipMatch( bool vote )
{
	if( !vote )
	{
		foreach( ent in GetPlayerArray() )
			Chat_ServerPrivateMessage( ent, LB_IFP_Translate( ent, "\x1b[32mResult: \x1b[36mThis match continues normally\n\x1b[35mTo start another skip vote, type \x1b[36m!skip \x1b[35mto start voting", "\x1b[32mResultado: \x1b[36mEsta partida continua normalmente\n\x1b[35mPara iniciar outra votação para pular, digite \x1b[36m!skip \x1b[35mpara começar a votação" ), false, false )
		file.onVote = false
		return
	}
	foreach( ent in GetPlayerArray() )
		Chat_ServerPrivateMessage( ent, LB_IFP_Translate( ent, "\x1b[38;5;196m================\n\x1b[32mResult: \x1b[31mThis match will be skipped!\n\x1b[38;5;196m================", "\x1b[38;5;196m================\n\x1b[32mResultado: \x1b[31mEsta partida será pulada!\n\x1b[38;5;196m================" ), false, false )
	wait 5
	SetGameState( eGameState.Postmatch )
}