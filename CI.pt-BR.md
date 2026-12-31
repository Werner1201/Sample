# Distribuição de fontes e CI

O Sample distribui apenas fontes. O GitHub gera um arquivo de fontes por tag. A CLI é compilada localmente com `blood build sample.cli.main -o sample.exe`. Nenhum binário ou APK é enviado à release.

O workflow no Windows verifica se todos os arquivos versionados contêm texto UTF-8 e usam formatos permitidos. Instala Android SDK 35, NDK r28c e JDK 21 e confere o SHA-256 do compilador Blood 0.0.26. Em uma cópia extraída sem Git, roda os testes dos pacotes, compila a CLI e executa setup, new e build. Confere a biblioteca ARM64, a entrada da NativeActivity, o ID do aplicativo, a assinatura, o alinhamento e a ausência de DEX.

Em cada push, um projeto externo importa os pacotes do núcleo, de gráficos, de Android e de armazenamento pelo SHA ou tag. A tag deve coincidir com os cinco manifestos. Apenas um build aprovado da tag pode criar uma release, com notas em inglês e português. A CI não executa um emulador.

Para testar manualmente, rode `sample run` no projeto criado. Toque duas vezes em Somar 1 e depois em Zerar. Confira os valores 2 e 0 na tela Vulkan.

A CI também compila `sample new saved --storage`. No emulador, salve um backup, altere o contador, encerre o processo e confira o valor ao reabrir. Confirme a restauração. Para testar rejeição, forneça um documento de outro aplicativo e verifique se os dados ativos não mudaram.

O terceiro projeto da CI usa `sample new contacts --forms`. Verifique no aparelho se o teclado abre, se Voltar descarta um rascunho e se o nome salvo continua depois de encerrar o processo.

O modelo --charts também gera um APK temporário. Para releases, envie main e a tag juntos com git push --atomic. Quando a tag da versão já aponta para o mesmo commit, só a execução da tag realiza o build Windows. Pull requests e execuções manuais preservam a validação completa.
