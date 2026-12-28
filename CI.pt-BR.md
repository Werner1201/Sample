# Build e distribuição

O arquivo completo do SDK contém fontes Blood, scripts de build e exemplos. O build de aplicativos usa o código oficial do Blood 0.0.26, fixado no commit 5e39bf1df33b6f948a10ad29dc8060682bf0233d. Ele gera um APK de teste ARM64 sem código Java ou DEX no app.

## Integração contínua

Em push, pull request e execução manual, o workflow no Windows instala Blood 0.0.26, Android SDK 35, Build Tools 35.0.0, NDK 28.2.13676358 e JDK 21. Depois roda os testes Blood, prepara o SDK em um diretório temporário e compila o exemplo. O job verifica a entrada de NativeActivity, a assinatura, o alinhamento de 16 KB e a ausência de DEX.

Os arquivos de trabalho são temporários no runner. O workflow não envia APKs, ZIPs do SDK, bibliotecas nativas ou outros binários ao GitHub. Builds de pull request não criam releases. O APK assinado para teste usa uma chave temporária do runner.

## Pacote Blood e release

O pacote puro se chama sample. Após criar a tag v0.2.0, um consumidor poderá adicioná-lo assim:

~~~powershell
blood pkg add github:Werner1201/Sample@v0.2.0 --name sample
~~~

O gerenciador do Blood usa tags Git para dependências GitHub. A CI da versão deve criar um consumidor de teste, adicionar a dependência pela tag, resolver a revisão, compilar ou testar o consumidor e só então criar a GitHub Release com notas. O GitHub fornece os arquivos-fonte automáticos da tag. A CI não deve anexar binários à release.

Em pushes para main, o teste usa o SHA do commit. Na tag, o teste usa a versão publicada. Para gerar o ZIP e a soma SHA-256 localmente, execute `powershell -NoProfile -ExecutionPolicy Bypass -File .\package.ps1`.

## Verificação manual

Em aparelho ARM64 compatível com Vulkan 1.1, abra o Sample, toque duas vezes em **Somar 1** e confirme o valor <code>2</code>. Toque em **Zerar** e confira <code>0</code>. Os controles são desenhados em Vulkan. Para testar, observe o app no aparelho, sem depender da hierarquia de Android Views.
