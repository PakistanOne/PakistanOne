# PakistanOne deployment diagram

This diagram shows how the Android APK connects to the hosted PakistanOne API. The Flutter app runs on the user’s phone. The API gateway routes requests to independently configured backend services.

```mermaid
flowchart LR
    subgraph Device[Android phone]
        App[PakistanOne Flutter app installed from APK]
    end

    subgraph Hosted[Hosted PakistanOne backend]
        Gateway[Node.js API gateway]
        Core[Auth, Education, Government, Health, Islamic, Alerts, Finance and News services]
        Identity[E-Identity service]
        Intent[Government intent classification]
    end

    Database[(MongoDB)]
    Vault[Cloudinary private document storage]
    Gemini[Gemini API]

    App -->|HTTPS requests| Gateway
    Gateway -->|Routes by API path| Core
    Gateway -->|Identity and vault requests| Identity
    Core -->|Services that persist data| Database
    Identity -->|Profiles and document metadata| Database
    Identity -->|Authenticated document storage| Vault
    Core -->|Government assistant queries| Intent
    Core -->|Configured assistant requests| Gemini
```

The deployment workspace is configured to use `https://pakistanone.kpitb.online`. For an APK built from this branch, set the gateway using `--dart-define=API_GATEWAY_URL=<deployed-gateway-url>`. The source defaults alone do not identify the endpoint embedded in a previously distributed APK.

The backend boundary groups logical services. It does not indicate that they share a server. The hosting provider, proxy or TLS setup, and physical database placement are not specified here because the repository does not establish them.

Repository references: [Flutter API configuration](../frontend/lib/core/network/api_config.dart), [gateway routing](../backend/api-gateway/server.js), [service configuration and data ownership](../backend/README.md).
