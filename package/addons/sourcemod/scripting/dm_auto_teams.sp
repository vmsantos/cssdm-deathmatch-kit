#pragma semicolon 1
#pragma newdecls required

#include <sourcemod>
#include <cstrike>
#include <sdktools>

int g_AssignedTeam[MAXPLAYERS + 1];
bool g_ForwardingJoinTeam[MAXPLAYERS + 1];
bool g_ExplicitSpectator[MAXPLAYERS + 1];
int g_LastAssignedTeam = CS_TEAM_CT;

public Plugin myinfo =
{
	name = "CSSDM Automatic FFA Teams",
	author = "vmsantos",
	description = "Automatically balances players across teams for CSSDM FFA",
	version = "1.0.0"
};

public void OnPluginStart()
{
	AddCommandListener(OnJoinTeam, "jointeam");
}

public void OnClientPutInServer(int client)
{
	g_AssignedTeam[client] = CS_TEAM_NONE;
	g_ForwardingJoinTeam[client] = false;
	g_ExplicitSpectator[client] = false;

	if (!IsFakeClient(client))
	{
		CreateTimer(1.0, Timer_AutoJoin, GetClientUserId(client), TIMER_FLAG_NO_MAPCHANGE);
	}
}

public void OnClientDisconnect(int client)
{
	g_AssignedTeam[client] = CS_TEAM_NONE;
	g_ForwardingJoinTeam[client] = false;
	g_ExplicitSpectator[client] = false;
}

public Action OnJoinTeam(int client, const char[] command, int args)
{
	if (client <= 0 || !IsClientInGame(client) || IsFakeClient(client))
	{
		return Plugin_Continue;
	}

	if (g_ForwardingJoinTeam[client])
	{
		return Plugin_Continue;
	}

	if (args > 0)
	{
		char requestedTeam[8];
		GetCmdArg(1, requestedTeam, sizeof(requestedTeam));
		if (StringToInt(requestedTeam) == CS_TEAM_SPECTATOR)
		{
			g_AssignedTeam[client] = CS_TEAM_NONE;
			g_ExplicitSpectator[client] = true;
			return Plugin_Continue;
		}
	}

	g_ExplicitSpectator[client] = false;
	int team = g_AssignedTeam[client];
	if (team != CS_TEAM_T && team != CS_TEAM_CT)
	{
		team = ChooseBalancedTeam();
		g_AssignedTeam[client] = team;
	}

	IssueJoinTeam(client, team);
	return Plugin_Handled;
}

public Action Timer_AutoJoin(Handle timer, int userid)
{
	int client = GetClientOfUserId(userid);
	if (client == 0 || !IsClientInGame(client) || g_ExplicitSpectator[client])
	{
		return Plugin_Stop;
	}

	int currentTeam = GetClientTeam(client);
	if (currentTeam == CS_TEAM_T || currentTeam == CS_TEAM_CT)
	{
		g_AssignedTeam[client] = currentTeam;
		return Plugin_Stop;
	}

	int team = ChooseBalancedTeam();
	g_AssignedTeam[client] = team;
	IssueJoinTeam(client, team);
	return Plugin_Stop;
}

void IssueJoinTeam(int client, int team)
{
	g_ForwardingJoinTeam[client] = true;
	FakeClientCommand(client, "jointeam %d", team);
	g_ForwardingJoinTeam[client] = false;
}

int ChooseBalancedTeam()
{
	int terrorists = GetTeamClientCount(CS_TEAM_T);
	int counterTerrorists = GetTeamClientCount(CS_TEAM_CT);

	if (terrorists < counterTerrorists)
	{
		g_LastAssignedTeam = CS_TEAM_T;
		return CS_TEAM_T;
	}

	if (counterTerrorists < terrorists)
	{
		g_LastAssignedTeam = CS_TEAM_CT;
		return CS_TEAM_CT;
	}

	g_LastAssignedTeam = (g_LastAssignedTeam == CS_TEAM_T) ? CS_TEAM_CT : CS_TEAM_T;
	return g_LastAssignedTeam;
}
