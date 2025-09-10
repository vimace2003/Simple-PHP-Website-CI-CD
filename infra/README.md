# Deploy Kubernetes (EKS)

## Explicação do CD

Para estender o pipeline de CI para Implantação Contínua (CD) com Kubernetes (EKS), basta adicionar uma etapa ao workflow do GitHub Actions que, após o push da imagem Docker, atualize o deployment no cluster.

Isso pode ser feito utilizando o action oficial do Kubernetes (`azure/k8s-deploy`) ou comandos `kubectl` para aplicar os manifestos e atualizar a imagem:

Exemplo de etapa extra no workflow:
```yaml
- name: Deploy to Kubernetes
  uses: azure/k8s-deploy@v4
  with:
    manifests: |
      k8s/deployment.yaml
      k8s/service.yaml
    images: DOCKERHUB_USERNAME/simple-php-website:latest
    namespace: default
```
Ou, usando kubectl:
```yaml
- name: Set up kubectl
  uses: azure/setup-kubectl@v3

- name: Deploy to EKS
  run: |
    kubectl apply -f k8s/deployment.yaml
    kubectl apply -f k8s/service.yaml
    kubectl set image deployment/simple-php-website simple-php-website=DOCKERHUB_USERNAME/simple-php-website:latest
```
Com isso, toda nova versão enviada ao Docker Hub será automaticamente implantada no cluster Kubernetes provisionado.
