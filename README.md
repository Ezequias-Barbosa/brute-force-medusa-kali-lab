# Simulando um Ataque de Brute Force de Senhas com Medusa e Kali Linux

Projeto educacional do Bootcamp Santander Cibersegurança, realizado somente em laboratório isolado, contra um serviço local criado para o teste e com usuário e senha fictícios. Nenhum sistema, conta ou pessoa real foi alvo.

## Objetivo

Compreender como ataques de força bruta exploram senhas fracas, demonstrar a auditoria controlada com o Medusa no Kali Linux e registrar medidas de prevenção.

## Ambiente

- Notebook com Windows 11 Pro e Hyper-V
- Kali Linux 2026.3 em máquina virtual
- Rede virtual interna isolada `Kali-Lab-Internal`, sem gateway para a internet
- Kali no endereço interno `192.168.50.10`
- Windows hospedeiro no endereço interno `192.168.50.1`
- Serviço SSH local criado somente para o laboratório
- Usuário fictício: `aluno_lab`
- Wordlist pequena, com cinco senhas candidatas, criada manualmente para o teste

> Adaptação registrada: as instruções do desafio permitem adaptar cenários e serviços. Em vez de baixar outra VM vulnerável, o teste usa um serviço local da própria VM isolada, reduzindo tempo de preparação e mantendo o objetivo de aprendizagem.

## Conceitos

- Força bruta: tentativa automatizada de várias senhas até encontrar a correta.
- Wordlist: lista de senhas candidatas.
- Password spraying: poucas senhas prováveis contra vários usuários, para reduzir bloqueios.
- Auditoria autorizada: teste feito com escopo, ambiente próprio e finalidade defensiva.

## Preparação

A verificação inicial encontrou:

- Medusa em `/usr/bin/medusa`
- SSH em `/usr/sbin/sshd`
- Nenhum caminho retornado para `vsftpd`
- Serviços SSH e vsftpd inicialmente inativos
- Nenhuma porta 21 ou 22 escutando antes da preparação
- Ping do Kali para o Windows hospedeiro com 3 respostas e 0% de perda

Como o FTP não estava disponível, o cenário adaptado utilizou SSH. Foi criado o usuário fictício `aluno_lab`, com uma senha curta e previsível definida apenas para o laboratório. O SSH foi configurado para permitir autenticação por senha somente desse usuário e negar login direto como `root`.

A wordlist fictícia ficou em `wordlists/senhas-lab.txt`:

```text
123456
senha123
admin123
lab123
kali123
```

## Mapeamento do serviço

Antes do teste de autenticação, o Nmap confirmou o serviço exposto na rede interna:

```bash
nmap -sV -p 22 192.168.50.10
```

Resultado principal:

```text
PORT   STATE SERVICE VERSION
22/tcp open  ssh     OpenSSH 10.4p1 Debian 5 (protocol 2.0)
```

A saída registrada está em `evidencias/nmap-ssh.txt`.

## Execução

O Medusa foi executado com uma tentativa por vez e configurado para parar ao encontrar uma credencial válida:

```bash
medusa \
  -h 192.168.50.10 \
  -u aluno_lab \
  -P ~/medusa-lab/senhas-lab.txt \
  -M ssh \
  -n 22 \
  -t 1 \
  -f \
  -O ~/medusa-lab/resultado-medusa.txt
```

## Resultado

O Medusa testou três senhas incorretas e encontrou a credencial fictícia na quarta tentativa:

```text
ACCOUNT FOUND: [ssh] Host: 192.168.50.10 User: aluno_lab Password: lab123 [SUCCESS]
```

Entre a primeira tentativa registrada e o sucesso passaram aproximadamente sete segundos. A saída registrada está em `evidencias/resultado-medusa.txt`.

Isso aconteceu porque a senha era curta, previsível, relacionada ao contexto do laboratório e estava presente em uma wordlist de apenas cinco candidatas. Além disso, o serviço permitiu tentativas repetidas sem bloqueio ou atraso progressivo suficiente para impedir o teste.

## Análise defensiva

Uma senha curta, previsível e presente em uma wordlist pequena pode ser descoberta rapidamente quando o serviço permite tentativas repetidas sem bloqueio ou atraso progressivo.

## Mitigações

- Usar senhas longas, únicas e geradas por gerenciador de senhas.
- Ativar autenticação multifator.
- Limitar tentativas e aplicar bloqueio temporário ou atraso progressivo.
- Preferir chaves SSH e desativar login por senha quando possível.
- Monitorar logs de autenticação e alertar sobre tentativas repetidas.
- Não reutilizar senhas entre serviços.
- Manter serviços de autenticação fora da internet pública sempre que possível.

## Estrutura do repositório

```text
.
├── README.md
├── evidencias/
│   ├── nmap-ssh.txt
│   └── resultado-medusa.txt
├── scripts/
│   └── verificar-ambiente.sh
└── wordlists/
    └── senhas-lab.txt
```

## Conclusão

O laboratório demonstra que a força de uma senha não depende só de conter letras e números: previsibilidade e ausência de controles contra tentativas repetidas tornam a credencial vulnerável. A defesa combina senha forte, autenticação multifator, limitação de tentativas e monitoramento.

## Referências

- Kali Linux: https://www.kali.org/
- Medusa: https://github.com/jmk-foofus/medusa
- Nmap: https://nmap.org/book/man.html
