#include <a_samp>

main()
{
    print("----------------------------------");
    print(" Meu servidor SA-MP iniciado!");
    print("----------------------------------");
}

public OnGameModeInit()
{
    SetGameModeText("Meu Servidor RP");
    AddPlayerClass(0, 1958.3783, 1343.1572, 15.3746, 269.1425, 0, 0, 0, 0, 0, 0);
    return 1;
}

public OnPlayerConnect(playerid)
{
    new string[128];
    new nome[MAX_PLAYER_NAME];
    GetPlayerName(playerid, nome, sizeof(nome));
    format(string, sizeof(string), "Bem-vindo ao servidor, %s!", nome);
    SendClientMessage(playerid, 0x00FF00FF, string);
    return 1;
}

public OnPlayerDisconnect(playerid, reason)
{
    return 1;
}

public OnPlayerSpawn(playerid)
{
    SendClientMessage(playerid, 0xFFFFFFFF, "Voce spawnou em Los Santos!");
    return 1;
}

public OnPlayerDeath(playerid, killerid, reason)
{
    return 1;
}

public OnPlayerCommandText(playerid, cmdtext[])
{
    if (strcmp(cmdtext, "/ajuda", true) == 0)
    {
        SendClientMessage(playerid, 0xFFFF00FF, "Comandos: /ajuda");
        return 1;
    }
    return 0;
}
