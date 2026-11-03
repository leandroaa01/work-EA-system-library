# Algebraic Structures - Library System

## Authors
This project was developed by Carlos Alberto de Lima Neto (<carlos.neto.087@ufrn.edu.br>), Eduardo Nestor Ferreira Marinho (<eduardonestormarinho228@gmail.com>), Guilherme Augusto Pondofe Santana (<guilherme.pondofe.107@ufrn.edu.br>), Leandro Andrade de Araujo (<leandro.andrade.401@ufrn.edu.br>), Lucas Apolônio, and Maria Fernanda Magalhaes Freitas (<fernanda.magalhaes.071@ufrn.edu.br>), as part of the *EA* course at UFRN.

## Compilling and Running
1 Clone this repository:

```bash
git clone https://github.com/leandroaa01/work-EA-system-library.git
```


2. Navigate to the project directory:

```bash
cd work-EA-system-library
```

3. Run the specification (requires [Maude](https://maude.cs.illinois.edu/) 3.x):

```bash
cd src
maude -no-banner demo-biblioteca.maude < /dev/null
```

   The last block of `reduce` commands of the test section (module `CONFERENCIA`) compares every test with its expected value and must print `true`.

4. (Optional) Run the exhaustive check of the invariant (everything in Maude, no extra tools):

```bash
maude -no-banner verificacao.maude < /dev/null
```
