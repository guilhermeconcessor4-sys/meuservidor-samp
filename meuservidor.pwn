#include <a_samp>

#define DIALOG_REGISTRO 1001
#define DIALOG_LOGIN 1002

new bool:Logado[MAX_PLAYERS];
new SenhaHash[MAX_PLAYERS][65];

main()
{
    print("----------------------------------");
    print(" Paradise Vida iniciado!");
    print("----------------------------------");
}

public OnGameModeInit()
{
    SetGameModeText("Paradise Vida");
    AddPlayerClass(0, 1958.3783, 1343.1572, 15.3746, 269.1425, 0, 0, 0, 0, 0, 0);
    return 1;
}

stock CaminhoConta(playerid, caminho[], tamanho)
{
    new nome[MAX_PLAYER_NAME];
    GetPlayerName(playerid, nome, sizeof(nome));
    format(caminho, tamanho, "%s.ini", nome);
}

stock SalvarConta(playerid)
{
    if(!Logado[playerid]) return 0;
    new caminho[64], linha[128];
    CaminhoConta(playerid, caminho, sizeof(caminho));
    new File:arquivo = fopen(caminho, io_write);
    if(!arquivo) return 0;
    format(linha, sizeof(linha), "Senha=%s\r\n", SenhaHash[playerid]);
    fwrite(arquivo, linha);
    format(linha, sizeof(linha), "Dinheiro=%d\r\n", GetPlayerMoney(playerid));
    fwrite(arquivo, linha);
    format(linha, sizeof(linha), "Level=%d\r\n", GetPlayerScore(playerid));
    fwrite(arquivo, linha);
    fclose(arquivo);
    return 1;
}

stock MostrarLogin(playerid)
{
    new caminho[64], nome[MAX_PLAYER_NAME], texto[256];
    CaminhoConta(playerid, caminho, sizeof(caminho));
    GetPlayerName(playerid, nome, sizeof(nome));
    if(fexist(caminho))
    {
        format(texto, sizeof(texto), "{FFFFFF}Bem-vindo de volta, {00FF00}%s{FFFFFF}!\n\nDigite sua senha para entrar:", nome);
        ShowPlayerDialog(playerid, DIALOG_LOGIN, DIALOG_STYLE_PASSWORD, "Login", texto, "Entrar", "Sair");
    }
    else
    {
        format(texto, sizeof(texto), "{FFFFFF}Bem-vindo, {00FF00}%s{FFFFFF}!\n\nCrie uma senha para sua conta:", nome);
        ShowPlayerDialog(playerid, DIALOG_REGISTRO, DIALOG_STYLE_PASSWORD, "Registro", texto, "Registrar", "Sair");
    }
}

stock EntrarNoJogo(playerid)
{
    Logado[playerid] = true;
    SetSpawnInfo(playerid, 0, 0, 1958.3783, 1343.1572, 15.3746, 269.1425, 0, 0, 0, 0, 0, 0);
    SpawnPlayer(playerid);
    SendClientMessage(playerid, 0xFFD700FF, "Ola, seja muito bem-vindo(a) a sua segunda vida virtual...");
    SendClientMessage(playerid, 0x00E5FFFF, "Aqui voce escolhe o seu proprio destino, seja ele legal ou ilegal.");
    SendClientMessage(playerid, 0x7CFC00FF, "Apenas aproveite a jornada que esta prestes a comecar.");
    SendClientMessage(playerid, 0xFF8C00FF, "Faca amigos, crie familias, crie seu proprio grupo de amigos e domine a cidade!");
    SendClientMessage(playerid, 0xFF69B4FF, "Paradise Vida, Na palma de sua mao");
}

public OnPlayerConnect(playerid)
{
    Logado[playerid] = false;
    SenhaHash[playerid][0] = '\0';
    MostrarLogin(playerid);
    return 1;
}

public OnPlayerDisconnect(playerid, reason)
{
    SalvarConta(playerid);
    Logado[playerid] = false;
    return 1;
}

public OnPlayerRequestClass(playerid, classid)
{
    if(!Logado[playerid])
    {
        SetPlayerPos(playerid, 1958.3783, 1343.1572, 15.3746);
        SetPlayerCameraPos(playerid, 1958.3783, 1340.0, 16.0);
        SetPlayerCameraLookAt(playerid, 1958.3783, 1343.1572, 15.3746);
        return 0;
    }
    return 1;
}

public OnPlayerRequestSpawn(playerid)
{
    if(!Logado[playerid])
    {
        MostrarLogin(playerid);
        return 0;
    }
    return 1;
}

public OnDialogResponse(playerid, dialogid, response, listitem, inputtext[])
{
    if(dialogid == DIALOG_REGISTRO)
    {
        if(!response) return Kick(playerid);
        if(strlen(inputtext) < 4 || strlen(inputtext) > 30)
        {
            SendClientMessage(playerid, 0xFF0000FF, "A senha precisa ter de 4 a 30 caracteres.");
            MostrarLogin(playerid);
            return 1;
        }
        new nome[MAX_PLAYER_NAME];
        GetPlayerName(playerid, nome, sizeof(nome));
        SHA256_PassHash(inputtext, nome, SenhaHash[playerid], 65);
        Logado[playerid] = true;
        GivePlayerMoney(playerid, 1000);
        SetPlayerScore(playerid, 1);
        SalvarConta(playerid);
        SendClientMessage(playerid, 0x00FF00FF, "Conta registrada com sucesso!");
        EntrarNoJogo(playerid);
        return 1;
    }
    if(dialogid == DIALOG_LOGIN)
    {
        if(!response) return Kick(playerid);
        new caminho[64], linha[128], senhaSalva[65], dinheiro = 0, level = 1;
        CaminhoConta(playerid, caminho, sizeof(caminho));
        new File:arquivo = fopen(caminho, io_read);
        if(!arquivo) return Kick(playerid);
        while(fread(arquivo, linha))
        {
            if(strfind(linha, "Senha=", true) == 0)
            {
                strmid(senhaSalva, linha, 6, strlen(linha), sizeof(senhaSalva));
                new pos = strfind(senhaSalva, "\r", true);
                if(pos != -1) senhaSalva[pos] = '\0';
                pos = strfind(senhaSalva, "\n", true);
                if(pos != -1) senhaSalva[pos] = '\0';
            }
            else if(strfind(linha, "Dinheiro=", true) == 0) dinheiro = strval(linha[9]);
            else if(strfind(linha, "Level=", true) == 0) level = strval(linha[6]);
        }
        fclose(arquivo);
        new nome[MAX_PLAYER_NAME], hashDigitado[65];
        GetPlayerName(playerid, nome, sizeof(nome));
        SHA256_PassHash(inputtext, nome, hashDigitado, sizeof(hashDigitado));
        if(strcmp(hashDigitado, senhaSalva, false) != 0)
        {
            SendClientMessage(playerid, 0xFF0000FF, "Senha incorreta!");
            MostrarLogin(playerid);
            return 1;
        }
        format(SenhaHash[playerid], 65, "%s", senhaSalva);
        ResetPlayerMoney(playerid);
        GivePlayerMoney(playerid, dinheiro);
        SetPlayerScore(playerid, level);
        SendClientMessage(playerid, 0x00FF00FF, "Login feito com sucesso!");
        EntrarNoJogo(playerid);
        return 1;
    }
    return 0;
}

stock MostrarRegistro(playerid)
{
ShowPlayerDialog(playerid, DIALOG_REGISTRO, DIALOG_STYLE_PASSWORD, "Paradise Vida - Registro", "Crie uma senha para sua conta:", "Registrar", "Sair");
return 1;
}

stock MostrarLogin(playerid)
{
ShowPlayerDialog(playerid, DIALOG_LOGIN, DIALOG_STYLE_PASSWORD, "Paradise Vida - Login", "Digite sua senha para entrar:", "Entrar", "Sair");
return 1;
}

stock EntrarNoJogo(playerid)
{
Logado[playerid] = true;
SetSpawnInfo(playerid, 0, 0, 1958.3783, 1343.1572, 15.3746, 269.1425, 0, 0, 0, 0, 0, 0);
SpawnPlayer(playerid);
return 1;
}
