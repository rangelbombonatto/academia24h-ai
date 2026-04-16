# Frontend Flutter - Academia 24h

> Projeto de exemplo criado por IA.

App Flutter com tela de login, listagem de atividades e agendamento de horários.

## Como usar

1. Abra a pasta `frontend` no terminal.
2. Instale dependências:

```powershell
flutter pub get
```

3. Execute o app em um dispositivo ou plataforma suportada:

```powershell
flutter devices
flutter run -d windows
```

ou, para web:

```powershell
flutter run -d chrome
```

Se quiser rodar em um emulador Android, certifique-se de ter um emulador aberto ou um dispositivo conectado e use:

```powershell
flutter run -d <device-id>
```

## Configuração da API

O app usa a variável `apiBaseUrl` em `lib/main.dart`.

- Para desktop/web no mesmo computador: `http://localhost:8000`
- Para emulador Android: `http://10.0.2.2:8000`

## Credenciais de teste

Use um dos usuários abaixo para entrar no app:

- email: `carlos@example.com`
- senha: `senha123`

ou

- email: `mariana@example.com`
- senha: `senha123`

### Administrador

- email: `admin@example.com`
- senha: `senha123`

O administrador pode cadastrar usuários do sistema e novas atividades no app.
