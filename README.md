# Diário de Fotos com Localização

App Flutter do Trabalho Final de Programação de Aplicativos para Dispositivos Móveis. O usuário tira uma foto, o app registra a latitude e a longitude do momento e guarda tudo no aparelho. Depois é possível rever os registros e abrir cada local no mapa.

## Instalar no celular (Android)

1. Abra a página **Releases** deste repositório no celular e entre na versão mais recente.
2. Toque em `diario-de-fotos.apk` para baixar e instalar. Se o Android avisar, permita instalar de "fontes desconhecidas".

Cada push na branch `main` gera um APK novo (aba **Actions**).

## Estrutura

| Pasta / arquivo | Conteúdo |
| --- | --- |
| `lib/models` | `Registro` (foto, data, descrição, coordenadas) |
| `lib/services` | Um serviço por recurso: câmera, localização, permissões, mapa, armazenamento |
| `lib/screens` | Telas: lista, novo registro, detalhes |
| `lib/utils` | Formatação de datas/coordenadas e mensagens |
| `android/app/src/main/AndroidManifest.xml` | Permissões de câmera e localização |

Pacotes: `image_picker`, `geolocator`, `permission_handler`, `shared_preferences`, `url_launcher`, `path_provider`.
