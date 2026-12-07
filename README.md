<div align="center">
  <img src="assets/logo-ara316.svg" alt="ARA 316 · MatriX Ada" width="560" />

  <h1>ARA 316 · MatriX Ada</h1>
  <p><strong>Sistemas lineares sob controle: pivoteie, reduza, resolva.</strong></p>

  <img src="https://img.shields.io/badge/Ada-2012%2B-7B1FA2?style=for-the-badge" alt="Ada 2012 ou superior" />
  <img src="https://img.shields.io/badge/álgebra-Gauss--Jordan-27B99A?style=for-the-badge" alt="Eliminação de Gauss-Jordan" />
  <img src="https://img.shields.io/badge/matriz-até%2020×20-536DFE?style=for-the-badge" alt="Matrizes de até 20 por 20" />
</div>

> O **ARA 316** recebe uma matriz e transforma a álgebra linear em comandos simples. Resolva `Ax = b`, encontre o determinante ou calcule a matriz inversa com eliminação de Gauss-Jordan e pivoteamento parcial.

## Veja a resolução

![Exemplo do ARA 316 resolvendo um sistema e calculando seu determinante](assets/screenshot-sistema.svg)

### Uma linha de cada vez

![Animação ilustrando a eliminação de Gauss-Jordan](assets/gauss-jordan-demo.gif)

## Três operações, uma ferramenta

| Comando | Resultado |
| --- | --- |
| `solve` | Solução do sistema linear `Ax = b` e determinante de `A` |
| `determinant` | Determinante calculado por eliminação com pivoteamento |
| `inverse` | Matriz inversa `A⁻¹`, quando ela existe |

O pivoteamento parcial escolhe o maior elemento disponível na coluna como pivô. Isso reduz a instabilidade numérica em comparação com a eliminação sem troca de linhas. Matrizes singulares ou sistemas sem solução única recebem uma mensagem de erro.

## Comece

### Requisitos

- Compilador GNAT para Ada (Ada 2012 ou superior).

### Compile

```bash
git clone https://github.com/allyxzs/ara316.git
cd ara316
gnatmake -o ara316 ara316.adb
```

No Windows, o executável criado será `ara316.exe`.

## Exemplos

### Resolver um sistema

Considere o sistema:

\[
\begin{cases}
4x + y = 1 \\
x + 3y = 2
\end{cases}
\]

Passe as linhas da matriz separadas por `;` e os valores separados por vírgula:

```bash
./ara316 solve "4,1;1,3" "1,2"
```

Saída aproximada:

```text
ARA 316 · Solução do sistema Ax = b
Solução:
  x 1 =  9.09090909090909E-02
  x 2 =  6.36363636363636E-01
Determinante =  1.10000000000000E+01
```

### Encontrar o determinante

```bash
./ara316 determinant "3,8;4,6"
```

Resultado: `det(A) = -14`.

### Calcular a inversa

```bash
./ara316 inverse "4,1;1,3"
```

A inversa aparece linha a linha. Se a matriz for singular, o programa explica por que não pode calcular uma inversa.

## Formato das entradas

- Cada linha da matriz fica separada por ponto e vírgula: `a,b;c,d`.
- Cada valor de uma linha fica separado por vírgula.
- A matriz precisa ser quadrada e ter até 20 linhas.
- No comando `solve`, o vetor independente tem o mesmo número de valores que a matriz tem de linhas.
- Use ponto como separador decimal, por exemplo `1.25`.

Exemplo de matriz `3 × 3`:

```bash
./ara316 determinant "2,1,3;0,4,2;1,0,5"
```

## Como funciona

1. O programa converte a matriz em uma estrutura numérica do tipo `Long_Float`.
2. Em cada coluna, seleciona o maior pivô em valor absoluto e troca as linhas quando necessário.
3. Para resolver ou inverter, normaliza a linha do pivô e elimina os demais valores da coluna.
4. Para o determinante, multiplica os pivôs e acompanha o sinal das trocas de linha.

Os cálculos usam o tipo `Long_Float` do compilador Ada. Pivôs muito pequenos em relação à escala da matriz são tratados como singulares para evitar apresentar uma solução numericamente instável como se fosse confiável.

## Estrutura do projeto

```text
.
├── ara316.adb
├── LICENSE
└── assets/
    ├── logo-ara316.svg
    ├── screenshot-sistema.svg
    └── gauss-jordan-demo.gif
```

O projeto não usa bibliotecas externas. Toda a lógica de parsing, pivoteamento e redução está no programa Ada.

## Licença

Licença [MIT](LICENSE).

<div align="center"><sub>ARA 316 · MatriX Ada · Álgebra linear com precisão</sub></div>
