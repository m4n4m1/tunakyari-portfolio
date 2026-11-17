class PostsController < ApplicationController
  before_action :set_post, only: %i[ show edit update destroy like ]
  before_action :authenticate_user!, only: :like

  # GET /posts or /posts.json
  def index
    @posts = Post.order(created_at: :desc)
  end

  # GET /posts/1 or /posts/1.json
  def show
  end

  def like
    post_like = @post.post_likes.find_by(user: current_user)

    if post_like
      post_like.destroy!
      notice = "いいねを取り消しました。"
    else
      @post.post_likes.create!(user: current_user)
      notice = "いいねしました。"
    end

    respond_to do |format|
      format.html { redirect_back fallback_location: posts_path, notice: notice }
      format.json { render json: { likes_count: @post.reload.likes_count, liked: !post_like } }
    end
  rescue ActiveRecord::RecordInvalid
    redirect_back fallback_location: posts_path, alert: "いいねを登録できませんでした。"
  end

  def submitted
    # ここはとりあえず確認メッセージだけ出す画面にする
  end

  # GET /posts/new
  def new
    @post = Post.new
  end

  # GET /posts/1/edit
  def edit
  end

  # POST /posts or /posts.json
  def create
    @post = Post.new(post_params)

    respond_to do |format|
      if @post.save
        format.html { redirect_to submitted_posts_path, notice: "Post was successfully created." }
        format.json { render :show, status: :created, location: @post }
      else
        format.html { render :new, status: :unprocessable_entity }
        format.json { render json: @post.errors, status: :unprocessable_entity }
      end
    end
  end

  # PATCH/PUT /posts/1 or /posts/1.json
  def update
    respond_to do |format|
      if @post.update(post_params)
        format.html { redirect_to @post, notice: "Post was successfully updated." }
        format.json { render :show, status: :ok, location: @post }
      else
        format.html { render :edit, status: :unprocessable_entity }
        format.json { render json: @post.errors, status: :unprocessable_entity }
      end
    end
  end

  # DELETE /posts/1 or /posts/1.json
  def destroy
    @post.destroy!

    respond_to do |format|
      format.html { redirect_to posts_path, status: :see_other, notice: "Post was successfully destroyed." }
      format.json { head :no_content }
    end
  end

  private
    # Use callbacks to share common setup or constraints between actions.
    def set_post
      @post = Post.find(params[:id])
    end

    # Only allow a list of trusted parameters through.
    def post_params
      params.require(:post).permit(:title, :body, :company_name, :user_id)
    end



end
