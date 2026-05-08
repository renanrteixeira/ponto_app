# Sistema de Ponto - Frontend (Flutter)

![Flutter](https://img.shields.io/badge/Flutter-%2302569B.svg?style=for-the-badge&logo=Flutter&logoColor=white)
![Dart](https://img.shields.io/badge/dart-%230175C2.svg?style=for-the-badge&logo=dart&logoColor=white)
![Java](https://img.shields.io/badge/java-%23ED8B00.svg?style=for-the-badge&logo=openjdk&logoColor=white)
![Spring](https://img.shields.io/badge/spring-%236DB33F.svg?style=for-the-badge&logo=spring&logoColor=white)
![MySQL](https://img.shields.io/badge/mysql-%23316192.svg?style=for-the-badge&logo=mysql&logoColor=white)
![JWT](https://img.shields.io/badge/JWT-black?style=for-the-badge&logo=JSON%20web%20tokens)

Sistema moderno e responsivo de **Controle de Ponto**, desenvolvido em Flutter. Este repositório contém a interface da aplicação (Frontend) que consome a API RESTful construída em Spring Boot.

## 🚀 Tecnologias Utilizadas

### Frontend
* **[Flutter](https://flutter.dev/)**: Framework UI do Google para criar aplicações compiladas nativamente.
* **[Dart](https://dart.dev/)**: Linguagem de programação otimizada para UI.
* **[Riverpod](https://riverpod.dev/)**: Gerenciamento de estado reativo e injeção de dependência.
* **[Dio](https://pub.dev/packages/dio)**: Cliente HTTP poderoso para comunicação com a API.
* **[Data Table 2](https://pub.dev/packages/data_table_2)**: Tabelas de dados avançadas e responsivas.

### Backend Integrado (Contexto)
A API que fornece os dados para este aplicativo utiliza:
* **Java** com **Spring Boot**
* **MySQL** para persistência de dados relacionais
* **JWT (JSON Web Tokens)** para autenticação, autorização e segurança
* Documentação automática de endpoints através do Swagger/OpenAPI

## 🔄 Fluxo do Sistema

A aplicação foi desenhada para facilitar a gestão de horários e cadastros corporativos de forma intuitiva. O fluxo principal da aplicação consiste nas seguintes etapas:

### 1. Autenticação e Segurança
- O usuário realiza o **Login** fornecendo suas credenciais na tela inicial.
- O backend valida a informação e retorna um token de segurança (JWT).
- Este token é interceptado de forma global pelo gerenciador de rede (`Dio`) para garantir que todas as transações seguintes (pesquisa, edição e deleção) estejam devidamente autenticadas.

### 2. Gestão Organizacional (Cadastros)
- Através de um menu lateral (Drawer) acessível em toda a plataforma, os administradores podem navegar entre os módulos gerenciais.
- A gestão da empresa permite cadastrar e manipular: **Empresas**, **Usuários do Sistema**, **Cargos e Papéis (Roles)**, **Tipos de Datas** e **Funcionários**.
- Todas as listagens utilizam interfaces limpas com a biblioteca *Data Tables 2*, que facilitam a busca, visualização e contam com modais interativos para atualizações.

### 3. Registro e Lançamento de Ponto
- A tela central de **Horas** possibilita registrar a data e hora exata da *Entrada* e *Saída* de cada funcionário, alimentando diretamente a base de cálculos da empresa.

### 4. Geração de Relatórios
- **Relatório Mensal**: O usuário informa o período desejado (mês/ano) e o aplicativo agrupa e consolida as métricas. É exibida uma lista de funcionários lado a lado com suas respectivas cargas de horas trabalhadas. No rodapé, um cálculo dinâmico fornece o **Total Fixo Corporativo** de horas. **Esta tabela pode ser exportada para Excel, PDF e impressa.**
- **Relatório Individual**: Visando a impressão formal para o Recursos Humanos, permite escolher um único funcionário e um período. O aplicativo monta uma "folha de ponto", destacando o nome da empresa, listando cronologicamente os dias do mês com sua *Entrada*, *Saída*, batidas isoladas (Entradas Extras) e o *Total Diário*. Por fim, exibe uma linha de rodapé com um espaço de assinatura para o colaborador. **Este relatório pode ser exportado para PDF e impresso diretamente.**

## 🛠️ Como Executar o Projeto

1. Certifique-se de que a API Backend esteja rodando na sua máquina. O endereço padrão das chamadas está configurado para o host local. *(Se necessário, você pode alterar a URL base em `lib/core/api_client.dart`)*.
2. Clone este repositório.
3. No diretório raiz, faça o download das bibliotecas do Flutter via terminal:
   ```bash
   flutter pub get
   ```
4. Execute o aplicativo em seu ambiente preferido (Chrome, Desktop ou Emulador):
   ```bash
   flutter run
   ```
