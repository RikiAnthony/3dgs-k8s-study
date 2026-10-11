# 進捗記録

更新日：2026-10-11

## 現在地

ローカルKubernetesの段階5-Lまで完了が報告され、Terraform・AWS/EKSの学習を進めている。GitHubの `main` にはローカル基盤とTerraformの `local-file` 実習がある。

今回の確認では、AWS/EKSのTerraformファイルと `k8s/overlays/eks/` はGitHubに見当たらない。2026-10-11のVS Code画面ではMac側に追加・変更ファイルが表示されているため、「手元での学習状況」と「GitHubに保存された状態」を分ける。

3DGSの計算、データ配信、Viewerは今回のGitHubコードでは未実装。APIの名前が `3dgs-api` であることだけをもって3DGSが動くとは扱わない。

## 状態の読み方

| 状態 | 意味 |
| --- | --- |
| 完了報告あり | 既存READMEや本人の学習記録に成功した結果がある。今回こちらで再実行したという意味ではない |
| コード確認済み | GitHubの該当ファイルを読んだ。実環境で動くかは別に確認する |
| 学習中 | 会話・画面から着手を確認できる。理解度と実行結果を一律に完了扱いにしない |
| 未反映 | Mac側で確認できる内容が、今回のGitHubのコードにはまだない |
| 未確認 | 成否や理解度を判断する根拠がまだない |

完了率の数値は設定しない。コードを書いたこと、動いたこと、説明できることを別々に確認する。

## 学習・実装の状況

| 項目 | 実装・設定 | 動作確認 | 理解・説明 | 根拠 |
| --- | --- | --- | --- | --- |
| Node.js API・Docker | コード確認済み | 完了報告あり | 個別の説明力は今回未確認 | `server.js`、`Dockerfile`、README |
| Pod・Deployment・Service | コード確認済み | 復旧・通信・負荷分散の完了報告あり | 学習記録あり | `k8s/base/`、提供された学習記録 |
| Probe・終了処理・更新 | コード確認済み | 完了報告あり | 学習記録あり | DeploymentのProbe/preStop、APIのSIGTERM処理 |
| Metrics・HPA・VPA | コード確認済み | 完了報告あり | 学習記録あり | ローカルoverlay、Helm values、README |
| Envoy Gateway・Helm・再構築 | コード確認済み | 2026-08-31の5-L完了報告あり | 学習記録あり | READMEの再構築手順と確認結果 |
| Terraform local-file | コード確認済み | init/plan/apply/destroyの実行結果は今回未確認 | 基礎学習に着手 | `infra/terraform/learning/local-file/main.tf`、コミット履歴 |
| Terraform AWS・ECR・EKS | Mac側で学習中、GitHub未反映 | 実行・削除結果は今回未確認 | VPC・IAM・control plane・Nodeなどを学習中 | 提供された会話と2026-10-11のVS Code画面 |
| 既存3DGSの表示・API配信 | GitHubでは未実装 | 未確認 | 既存データから始める方針あり | 提供された2026-08-31の計画 |
| GitHubへの保存・接続 | 非公開リポジトリを作成し、アクセスを追加 | 読み取りとpush権限を確認 | 発行・コミット・pushの違いを説明済み | 2026-10-11のプラグイン確認 |

AWSリソースが現在存在するか、費用が発生しているか、削除が完了したかは、このリポジトリの内容からは判断できない。

## 今回確認できたコード

2026-10-11に確認した `main` の基準コミット：
[`7140eed`](https://github.com/RikiAnthony/3dgs-k8s-study/commit/7140eedccb8455434f45c789277405a1fbeb079f)
（Terraform local-file実習の追加）。

- `Dockerfile`：Node.jsの元Imageをdigest（Image内容を識別する値）で固定。
- `server.js`：`/`、`/health`、`/slow`、`/cpu` を実装。`/cpu` はCPU負荷の検証用。`SIGTERM` を受けたときに終了処理を行う。
- `k8s/base/deployment.yaml`：Imageは `3dgs-api:0.6`。起動・稼働確認、終了処理、CPU/メモリ設定を含む。
- `k8s/overlays/local/kustomization.yaml`：HPA、VPA、GatewayClass、Gateway、HTTPRouteを参照。
- `infra/helm/`、`infra/kind/`、`infra/versions.env`：ローカル環境の再構築に使う設定を保存。
- `infra/terraform/learning/local-file/main.tf`：Terraformでローカルのテキストファイルを作るResourceと、パスを表示するOutputを定義。

以前添付されたDockerfileやDeploymentとGitHubの最新版には差がある。今後のコード確認ではGitHubの対象コミットを優先し、古い添付ファイルの状態を現在地として使わない。

## 次に確認すること

- [ ] Mac側の追加・変更を本人が確認し、必要なコードをコミットしてpushする。
- [ ] 反映されたAWS/EKSのファイルごとに「何を作るか」「誰が使う権限か」「通信の経路」を整理する。
- [ ] Terraformのplan/apply/destroy、ECR、EKSについて実際に行った操作と結果を記録する。
- [ ] AWSリソースの現在の状態と、実験後の削除結果を本人の確認に基づいて記録する。
- [ ] 3DGS-Aで表示するサンプルを決め、表示と視点移動を確認する。

これは新たなAWS構築の指示ではない。すでに実行した内容があれば、その結果を先に記録して、不要な再作成を避ける。

## 更新履歴

### 2026-10-11：GitHub接続と計画の整理

- GitHubプラグインから `RikiAnthony/3dgs-k8s-study` を読み取り、push権限を確認。
- READMEに計画・進捗へのリンクと現在地を追加。
- ローカルKubernetesの完了報告と、AWS/EKSの学習中・GitHub未反映の状態を分けて記録。
- 古い学習資料の「5-Jの直前」よりも、後のREADMEと2026-08-31の会話まとめにある「5-L完了」を採用。
- 3DGS-A〜Lの番号を維持し、Cの追加処理を表示・配信の完成後へ移した。最初の作品を小さく完成させ、Kubernetes学習と接続するため。
- 本人は実装コードを理解しながら書き、アシスタントはMarkdownの計画・進捗・説明を更新する役割を明記。

### 2026-09-04 JST：Terraformの最初の実習をGitに保存

- コミット `7140eed` にlocal-fileの実習とProviderのロックファイルを保存。
- コミット日時は2026-09-03 UTC。ここでは日本時間で記録。
- コード保存の記録であり、実行成功や理解の完了を示す記録とは区別する。

### 2026-08-31：ローカル基盤の再構築完了を記録

- 既存READMEと提供された会話まとめでは、空のkindクラスタから再構築し、直接通信・Gateway経由のHTTP 200・Metrics/HPA/VPAの観測を確認したと報告。
- 今回の更新で再実行はしていない。過去の確認結果として引き継ぐ。

## 進捗更新のルール

1. 本人が実装コードを書き、コミットしてpushする。アシスタントは依頼時にGitHubの最新版と差分を読む。
2. アシスタントが編集する基本範囲はREADMEと `docs/` のMarkdown。JavaScript、Dockerfile、Terraform、Kubernetes YAMLなどの実装・設定は、個別に変更を依頼された場合だけ編集する。
3. コードだけで分かることは「実装・設定」に記録し、動作確認はコマンドの結果・ログ・本人の報告を根拠に記録する。
4. 理解の確認は「本人が構成や結果を自分の言葉で説明できた」などの根拠を添える。ファイルの存在から理解済みとは推測しない。
5. 完了、未確認、未反映を区別し、日付と参照したコミットを残す。計画を変更したら理由も残す。
6. GitHubに反映した文書はMac側にも取り込む。未コミットの変更がある場合は先に差分を確認し、本人の作業を保存してから取り込む。

更新を依頼するときは、例えば「コードをpushした。ECRへのImage送信は成功、EKSのPod起動はまだ。進捗を更新して」と伝えると、実装と確認結果を対応させやすい。常時監視は行わず、依頼のたびに確認・更新する。
