# 3DGS API on Kubernetes

Node.jsで作成した検証用APIを、Docker・kind・Kubernetes・Envoy Gatewayで動かす学習プロジェクトです。

現時点の`3dgs-api`は、3D Gaussian Splatting（3DGS）の計算処理そのものではありません。KubernetesのDeployment、Service、Gateway API、HPA、VPAなどを学習し、将来3DGS処理へ置き換えるための軽量な検証用APIです。

## 計画と進捗（2026-10-11更新）

- [学習・実装ロードマップ](docs/ROADMAP.md)：全体の順序、各段階の完了条件、次に取り組む内容。
- [進捗記録](docs/PROGRESS.md)：実装・動作確認・理解の状況と、確認できた根拠。
- [確認テストと理解度](docs/UNDERSTANDING.md)：過去の回答、暫定評価、復習と再確認の項目。

ローカルKubernetesの段階5-Lは、既存READMEと学習記録で完了が報告されています。現在はTerraform・AWS/EKSの実習と理解の振り返りを進めています。過去の会話にはEKSでの外部公開とv1→v2更新の成功記録がありますが、実習の成功と構成を説明できることは分けて記録します。ただし、今回確認したGitHubのコードはTerraformの `local-file` 実習までで、Mac側にあるAWS/EKSの追加ファイルはまだ反映されていません。GitHubにファイルがあることと、実環境で動作確認できたことを分けて記録します。

3DGSの最初の作品は、既存データを自分のAPIから配信し、ブラウザで表示するアプリをDocker・ローカルKubernetesへ載せることを目指します。画像から3DGSを生成する処理は、その後の拡張です。

実装コードは本人が理解しながら作成し、アシスタントは計画・説明・進捗・理解度のMarkdownを更新します。文書の変更は作業ブランチへpushし、PR（変更内容を確認して取り込む提案）を作成して、本人の確認後にmainへ取り込みます。詳細な運用は[進捗更新のルール](docs/PROGRESS.md#進捗更新のルール)を参照してください。

## ローカル基盤の到達点

- Docker ImageからNode.js APIを起動
- kind上にKubernetesクラスタを再構築
- Kustomizeでローカル環境用Manifestを生成・適用
- HelmでEnvoy Gateway、Metrics Server、VPAを導入
- Envoy Gateway経由で`/`と`/health`へアクセス
- HPAがMetrics ServerのCPUメトリクスを取得
- VPAをRecommendation-only（`updateMode: Off`）で利用
- Git管理した設定と固定したバージョンだけで、空のクラスタから環境を再現

段階5-L「再構築・再現性確認」は、2026-08-31に完了しました。

## 全体構成

```mermaid
flowchart TB
    Client["curl / Client"] --> Proxy["Envoy Proxy"]
    Proxy --> Service["Service: 3dgs-api"]
    Service --> App["3dgs-api Pod"]

    GatewayAPI["GatewayClass / Gateway / HTTPRoute"] --> Controller["Envoy Gateway Controller"]
    Controller --> Proxy

    Metrics["Metrics Server"] --> HPA["HPA Controller"]
    HPA --> Deployment["Deployment: 3dgs-api"]
    VPA["VPA Recommender"] --> Recommendation["VPA Recommendation"]
    App --> Metrics
    Deployment --> App
```

### Control planeとdata plane

| 区分                        | この環境で該当するもの                                          | 役割                                             |
| --------------------------- | --------------------------------------------------------------- | ------------------------------------------------ |
| Kubernetes control plane    | API Server、etcd、Scheduler、Controller Manager                 | クラスタ全体の状態を管理する                     |
| Envoy Gateway control plane | `Deployment/envoy-gateway`とそのPod                             | Gateway APIを監視し、Envoy Proxyの構成を作る     |
| Envoy data plane            | `Deployment/envoy-default-3dgs-api-gateway-*`とそのPod・Service | 実際のHTTPリクエストを受け、`3dgs-api`へ転送する |
| Application data plane      | `Service/3dgs-api`と`3dgs-api` Pod                              | APIリクエストを処理して応答する                  |

## ディレクトリ構成

```text
.
├── Dockerfile
├── package.json
├── server.js
├── docs
│   ├── ROADMAP.md
│   ├── PROGRESS.md
│   └── UNDERSTANDING.md
├── infra
│   ├── versions.env
│   ├── kind
│   │   └── cluster.yaml
│   ├── helm
│   │   ├── envoy-gateway
│   │   │   └── values.yaml
│   │   ├── metrics-server
│   │   │   └── values.yaml
│   │   └── vpa
│   │       └── values.yaml
│   └── terraform
│       └── learning
│           └── local-file
└── k8s
    ├── base
    │   ├── deployment.yaml
    │   ├── service.yaml
    │   └── kustomization.yaml
    ├── overlays
    │   ├── local
    │   └── production
    ├── examples
    └── pod.yaml
```

### `infra/`と`k8s/`の違い

| 場所                       | 管理対象                                   | 適用する道具                |
| -------------------------- | ------------------------------------------ | --------------------------- |
| `infra/kind/`              | ローカルKubernetesクラスタの構成           | `kind create cluster`       |
| `infra/helm/`              | Envoy Gateway、Metrics Server、VPAの設定値 | `helm upgrade --install -f` |
| `infra/versions.env`       | kind nodeとHelm Chartの固定バージョン      | Shellの`source`             |
| `k8s/base/`                | 環境共通のアプリDeploymentとService        | Kustomize                   |
| `k8s/overlays/local/`      | ローカル固有の差分、Gateway、HPA、VPA      | `kubectl apply -k`          |
| `k8s/overlays/production/` | 将来の本番環境用差分                       | Kustomize                   |

`k8s/examples/`と`k8s/pod.yaml`は学習用の単独ファイルです。`k8s/overlays/local/kustomization.yaml`から参照されていないため、`kubectl apply -k k8s/overlays/local`では適用されません。

## 固定している主なバージョン

| 対象                          | 検証済みバージョン                    |
| ----------------------------- | ------------------------------------- |
| Kubernetes / kind node        | v1.36.1                               |
| Envoy Gateway Chart / App     | v1.9.0                                |
| Metrics Server Chart          | 3.14.0（App 0.9.0）                   |
| Vertical Pod Autoscaler Chart | 0.11.0（App 1.7.1）                   |
| Node.js base image            | Node.js v24.20.0相当のdigest固定image |
| Application image             | `3dgs-api:0.6`                        |

正確なkind node imageとHelm Chartのバージョンは`infra/versions.env`を参照します。Dockerのbase imageは`Dockerfile`でdigestまで固定しています。

## 前提ツール

次のCLIとDocker Desktopが必要です。

```bash
docker version
kind version
kubectl version --client
helm version
```

この手順はmacOS、Docker Desktop、kindで検証しています。

## 空の環境から再構築する

以下はリポジトリのルートで実行します。

### 1. バージョンとクラスタ名を読み込む

```bash
source infra/versions.env

CLUSTER_NAME=3dgs-repro
KUBE_CONTEXT="kind-${CLUSTER_NAME}"
```

### 2. kindクラスタを作る

```bash
kind create cluster \
  --name "$CLUSTER_NAME" \
  --image "$KIND_NODE_IMAGE" \
  --config infra/kind/cluster.yaml

kubectl --context "$KUBE_CONTEXT" \
  get nodes
```

### 3. アプリのDocker Imageをbuildしてkindへ読み込む

```bash
docker build \
  -t 3dgs-api:0.6 \
  .

kind load docker-image \
  3dgs-api:0.6 \
  --name "$CLUSTER_NAME"
```

`docker build`で作られるImageは、最初はMac側のDockerにあります。`kind load docker-image`によって、そのImageをkind node内のcontainer runtimeへコピーします。その後、Kubernetesが`3dgs-api:0.6`からPod内のContainerを起動します。

### 4. Helm repositoryを登録する

```bash
helm repo add \
  metrics-server \
  https://kubernetes-sigs.github.io/metrics-server/ \
  --force-update

helm repo add \
  autoscaler \
  https://kubernetes.github.io/autoscaler \
  --force-update

helm repo update
```

### 5. Envoy Gatewayをインストールする

```bash
helm upgrade --install eg \
  oci://docker.io/envoyproxy/gateway-helm \
  --version "$ENVOY_GATEWAY_CHART_VERSION" \
  --namespace envoy-gateway-system \
  --create-namespace \
  --kube-context "$KUBE_CONTEXT" \
  -f infra/helm/envoy-gateway/values.yaml \
  --wait \
  --timeout 5m
```

このReleaseはGateway APIのCRDとEnvoy Gateway Controllerなどを導入します。Release名`eg`と、後で作成する`GatewayClass/envoy`は名前で接続されているわけではありません。

### 6. Metrics Serverをインストールする

```bash
helm upgrade --install metrics-server \
  metrics-server/metrics-server \
  --version "$METRICS_SERVER_CHART_VERSION" \
  --namespace kube-system \
  --kube-context "$KUBE_CONTEXT" \
  -f infra/helm/metrics-server/values.yaml \
  --wait \
  --timeout 5m
```

kindのkubelet証明書をローカル学習環境で扱えるよう、valuesでは`--kubelet-insecure-tls`を追加しています。本番環境へそのまま転用する設定ではありません。

### 7. VPAをインストールする

```bash
helm upgrade --install vpa \
  autoscaler/vertical-pod-autoscaler \
  --version "$VPA_CHART_VERSION" \
  --namespace kube-system \
  --kube-context "$KUBE_CONTEXT" \
  -f infra/helm/vpa/values.yaml \
  --wait \
  --timeout 5m
```

ローカル設定ではRecommenderだけを有効にし、UpdaterとAdmission Controllerを無効にしています。アプリ側のVPAも`updateMode: Off`なので、推奨値は表示しますがPodのresourcesは自動変更しません。

### 8. Kustomizeの出力を事前確認する

```bash
kubectl kustomize \
  k8s/overlays/local \
  > /tmp/3dgs-local-rendered.yaml

grep '^kind:' \
  /tmp/3dgs-local-rendered.yaml |
  sort |
  uniq -c
```

このoverlayから直接生成される主なオブジェクトは次の8個です。

- ConfigMap
- Deployment
- Service
- HorizontalPodAutoscaler
- VerticalPodAutoscaler
- GatewayClass
- Gateway
- HTTPRoute

ReplicaSet、Pod、EndpointSlice、Envoy Proxy用Deployment/Serviceなどは、適用後にKubernetesやEnvoy GatewayのControllerが生成します。

### 9. アプリManifestを適用する

```bash
kubectl --context "$KUBE_CONTEXT" \
  apply -k k8s/overlays/local

kubectl --context "$KUBE_CONTEXT" \
  rollout status deployment/3dgs-api \
  --namespace default \
  --timeout 5m
```

Helm add-onを先に導入するのは、`Gateway`や`VerticalPodAutoscaler`を適用する前に、それぞれのCRDとControllerをクラスタへ用意するためです。

## 動作確認

### KubernetesとHelm

```bash
kubectl --context "$KUBE_CONTEXT" \
  get nodes

kubectl --context "$KUBE_CONTEXT" \
  get pods \
  --all-namespaces

helm list \
  --all-namespaces \
  --kube-context "$KUBE_CONTEXT"
```

### Gateway APIとEnvoy

```bash
kubectl --context "$KUBE_CONTEXT" \
  get gatewayclass

kubectl --context "$KUBE_CONTEXT" \
  get gateway,httproute \
  --all-namespaces

kubectl --context "$KUBE_CONTEXT" \
  get deployment,pod,service \
  --namespace envoy-gateway-system
```

リクエスト設定の接続関係は次のとおりです。

```text
GatewayClass/envoy
  └─ controllerName: gateway.envoyproxy.io/gatewayclass-controller

Gateway/3dgs-api-gateway
  └─ gatewayClassName: envoy

HTTPRoute/3dgs-api-route
  ├─ parentRefs → Gateway/3dgs-api-gateway
  └─ backendRefs → Service/3dgs-api:8000

Service/3dgs-api
  └─ selector → 3dgs-api Pod
```

### アプリへ直接アクセスする

```bash
kubectl --context "$KUBE_CONTEXT" \
  port-forward \
  service/3dgs-api \
  8000:8000
```

別のTerminalから確認します。

```bash
curl -i http://localhost:8000/health
curl -i http://localhost:8000/
```

### Envoy Gateway経由でアクセスする

Envoy Gatewayが生成したdata plane Service名を取得します。

```bash
ENVOY_PROXY_SERVICE="$(
  kubectl --context "$KUBE_CONTEXT" \
    get service \
    --namespace envoy-gateway-system \
    -o name |
  grep '^service/envoy-default-3dgs-api-gateway-' |
  head -n 1
)"

printf '%s\n' "$ENVOY_PROXY_SERVICE"

kubectl --context "$KUBE_CONTEXT" \
  port-forward \
  --namespace envoy-gateway-system \
  "$ENVOY_PROXY_SERVICE" \
  8888:80
```

別のTerminalから確認します。

```bash
curl -i http://localhost:8888/health
curl -i http://localhost:8888/
```

この場合、`port-forward`で外部LoadBalancer部分は迂回しますが、Envoy ProxyからHTTPRoute、Service、アプリPodまでのクラスタ内経路は実際に通ります。

### Metrics、HPA、VPA

```bash
kubectl --context "$KUBE_CONTEXT" \
  get apiservice v1beta1.metrics.k8s.io

kubectl --context "$KUBE_CONTEXT" \
  top nodes

kubectl --context "$KUBE_CONTEXT" \
  top pods \
  --all-namespaces

kubectl --context "$KUBE_CONTEXT" \
  get hpa 3dgs-api \
  --namespace default

kubectl --context "$KUBE_CONTEXT" \
  get vpa 3dgs-api-vpa \
  --namespace default
```

成功時は次を確認できます。

- Metrics APIServiceが`Available=True`
- `kubectl top`にCPUとMemoryの値が出る
- HPAのCPU欄が`<unknown>`ではなく実測値になる
- VPAにCPUとMemoryの推奨値が出る

## kindでのGatewayステータス

このローカル環境には、クラウドのLoadBalancerへ外部アドレスを割り当てる仕組みがありません。そのため、Envoy ProxyのServiceが`EXTERNAL-IP: <pending>`となり、Gatewayの`ADDRESS`が空、`PROGRAMMED=False`になる場合があります。

この状態でも、HTTPRouteの`Accepted=True`と`ResolvedRefs=True`を確認し、Envoy Proxy Serviceへの`port-forward`でHTTP 200が返れば、ローカルでのGateway経路は検証できます。本番環境では外部アドレスが割り当てられ、Gatewayが正常にProgrammedされることも確認する必要があります。

## 削除と再実行

kindクラスタを削除すると、そのクラスタ内のPod、Service、CRD、Helm Releaseなどはすべて削除されます。

```bash
kind delete cluster \
  --name "$CLUSTER_NAME"
```

Mac側のGitファイルとDocker Imageは残ります。再度「空の環境から再構築する」の手順を実行すれば、同じ構成を作り直せます。

## 再現性確認の結果

空の`3dgs-repro`クラスタに対して、次の入力だけから環境を再構築できました。

1. Gitで管理されたDockerfile、Helm values、kind設定、Kustomize Manifest
2. `infra/versions.env`で固定したkind nodeとHelm Chartのバージョン
3. digestを固定したNode.js base image

確認済みの結果は次のとおりです。

- Kubernetes nodeが`Ready`
- Envoy Gateway、Metrics Server、VPA Recommenderが稼働
- `3dgs-api`が`Running`かつ`Ready`
- アプリへ直接アクセスしてHTTP 200
- Envoy Gateway経由でHTTP 200
- Metrics Server、HPA、VPAの観測値を取得

これにより、手作業で偶然動いた環境ではなく、Gitに残した入力から再構築できるローカルKubernetes環境になっています。

## 次の段階

段階7「AWS/EKSへのデプロイ」では、ECRへのDocker Image保存、TerraformによるEKS・Node Group・AWS Load Balancer Controllerの構築、NLB経由でのAPI公開、v1からv2へのRollingUpdateとrollback、Terraformによる削除まで確認しました。

現在は段階8「クラウド上のオートスケール」に進んでいます。ECRとEKS環境を再構築し、HPAによるPod数の増減とCluster AutoscalerによるEC2 Node数の増減を確認します。実習後は課金を抑えるため、AWSリソースを削除します。
