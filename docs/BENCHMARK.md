# Benchmark

Este projeto ainda não inclui um benchmark oficial porque os números dependem de:

- versão do Firebird;
- tipo de disco;
- rede local ou remoto;
- tamanho das tabelas;
- índices;
- configuração do FireDAC;
- versão do Delphi;
- arquitetura 32/64 bits.

## Sugestão de benchmark futuro

Medir:

| Cenário | Métrica sugerida |
|---|---|
| Abrir conexão | ms por conexão |
| SELECT simples | ms por execução |
| SELECT parametrizado | ms por execução |
| INSERT individual | linhas/segundo |
| INSERT em transação | linhas/segundo |
| Scalar COUNT | ms por execução |

## Exemplo de abordagem

Use `TStopwatch` para medir cada cenário em 100, 1.000 e 10.000 execuções, sempre descartando a primeira rodada por aquecimento de cache.
