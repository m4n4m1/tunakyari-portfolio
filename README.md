# README

ログイン機能のためにdeviseというgemを入れたので普通にやったらエラーが起きると思います。下記の手順を実行してください



1.元のdockerイメージにタグをつけてバックアップ

docker image tag sdp_rails:latest sdp_rails:base



確認

docker image ls



こんな感じになっていればok

REPOSITORY         TAG          IMAGE ID

sdp_rails          base         ...

sdp_rails          latest       ...



2.新しいイメージを作る、ここでdeviseのgemがインストールされる

docker image build --tag sdp_rails .



確認

docker image ls



こんな感じになっていればok

REPOSITORY         TAG          IMAGE ID

sdp_rails          latest       ...        ※ ← 新たに作成されたイメージ

sdp_rails          base         ...        ※ ← 最初に作成したバックアップ



3.下記どちらかのコマンドでdockerコンテナ内のターミナルに入る
（*人によってどっちかのコマンドしか実行できないかもしれないです。
*サーバーを立てているときは実行できないので一回サーバーを閉じてから実行してください）

rails-start /bin/bash 

or 

docker run --rm -it -p 3000:3000 -v .:/rails sdp_rails /bin/bash



↓うまくいけばDockerコンテナ内のターミナルが起動。

rails@xxxxxxxxxxxx:/rails$   



4.上記のdockerコンテナ内のターミナルで下記を実行(新しくdockerイメージを作成したため再度テーブルを作成)

rake db:migrate



これでうまく動くようになるはず（うまくいかなかったらモアまで）

最初はアカウントを作成から適当にアカウントとパスワードを作ってログインしてください

例

アカウント:test@test


password:123456
