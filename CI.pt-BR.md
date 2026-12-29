# Distribuição de fontes e CI

O Sample distribui apenas fontes. O GitHub gera um arquivo de fontes por tag. A CLI é compilada localmente com `blood build sample.cli.main -o sample.exe`. Nenhum binário ou APK é enviado à release.

O workflow no Windows verifica se todos os arquivos versionados contêm texto UTF-8 e usam formatos permitidos. Instala Android SDK 35, NDK r28c e JDK 21 e confere o SHA-256 do compilador Blood 0.0.26. Em uma cópia extraída sem Git, roda os testes dos pacotes, compila a CLI e executa setup, new e build. Confere a biblioteca ARM64, a entrada da NativeActivity, o ID do aplicativo, a assinatura, o alinhamento e a ausência de DEX.

Em cada push, um projeto externo importa o núcleo e o pacote Android pelo SHA ou tag. A tag deve coincidir com os três manifestos. Apenas um build aprovado da tag pode criar uma release, com notas em inglês e português. A CI não executa um emulador.

Para testar manualmente, rode `sample run` no projeto criado. Toque duas vezes em Somar 1 e depois em Zerar. Confira os valores 2 e 0 na tela Vulkan.
