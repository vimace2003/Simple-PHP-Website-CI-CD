## Implantação Contínua (CD)

Para estender o pipeline de CI para CD, basta adicionar uma etapa ao workflow do GitHub Actions que, após o push da imagem Docker, execute o deploy na AWS ECS/Fargate. Isso pode ser feito usando o action oficial da AWS (`aws-actions/amazon-ecs-deploy-task-definition`) para atualizar a definição de tarefa e reiniciar o serviço com a nova imagem.

Exemplo de etapa extra no workflow:

```yaml
- name: Deploy to Amazon ECS
  uses: aws-actions/amazon-ecs-deploy-task-definition@v1
  with:
    task-definition: infra/ecs-task-def.json
    service: simple-php-website-service
    cluster: simple-php-website-cluster
    wait-for-service-stability: true
```

Com isso, toda nova versão enviada ao Docker Hub será automaticamente implantada na infraestrutura provisionada pela AWS ECS/Fargate.

## Estratégia de Observabilidade

Para monitorar a aplicação em produção na AWS ECS/Fargate, eu escolheria a seguinte stack de observabilidade:

- **AWS CloudWatch**: Para logs, métricas e alarmes nativos do ECS/Fargate.
- **Prometheus + Grafana**: Para coleta e visualização de métricas customizadas da aplicação PHP, caso seja necessário detalhamento além do CloudWatch.
- **AWS X-Ray**: Para rastreamento de requisições e análise de performance da aplicação.

**Justificativa:**
- O CloudWatch já está integrado ao ECS/Fargate, facilitando a configuração e reduzindo custos operacionais.
- Prometheus e Grafana são padrões de mercado para métricas customizadas e dashboards avançados.
- O X-Ray permite identificar gargalos e rastrear requisições de ponta a ponta.

**Principais métricas a serem coletadas:**
1. **Taxa de Erros HTTP (4xx/5xx):** Para identificar falhas e problemas de disponibilidade.
2. **Tempo de Resposta das Requisições:** Para monitorar a performance percebida pelo usuário.
3. **Uso de CPU e Memória dos containers:** Para garantir que a aplicação está rodando dentro dos limites e evitar sobrecarga ou desperdício de recursos.
