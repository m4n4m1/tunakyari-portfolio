class EventsController < ApplicationController
  before_action :set_event, only: %i[ show edit update destroy toggle_interest ]

  # GET /events or /events.json
  def index
    # --- 日付の処理 ---
    @start_date = params[:start_date] ? Date.parse(params[:start_date]) : Date.today
    @end_date = @start_date + 6.days
    
    # 基本のイベント取得
    @events = Event.where(time: @start_date.beginning_of_day..@end_date.end_of_day)

    # --- フィルタリング処理 ---
    case params[:filter]
    when 'online'
      @events = @events.where(online: true)
    when 'in_person'
      @events = @events.where(online: false)
    when 'interested'
      # セッションから保存されたIDを取り出す（なければ空の配列）
      interested_ids = session[:interested_events] || []
      # そのIDに含まれるイベントだけを検索
      @events = @events.where(id: interested_ids)
    end

    @events = @events.order(time: :asc)
  end

  # GET /events/1 or /events/1.json
  def show
  end

  # GET /events/new
  def new
    @event = Event.new
  end

  # GET /events/1/edit
  def edit
  end

  # POST /events or /events.json
  def create
    @event = Event.new(event_params)

    respond_to do |format|
      if @event.save
        format.html { redirect_to @event, notice: "Event was successfully created." }
        format.json { render :show, status: :created, location: @event }
      else
        format.html { render :new, status: :unprocessable_entity }
        format.json { render json: @event.errors, status: :unprocessable_entity }
      end
    end
  end

  # PATCH/PUT /events/1 or /events/1.json
  def update
    respond_to do |format|
      if @event.update(event_params)
        format.html { redirect_to @event, notice: "Event was successfully updated." }
        format.json { render :show, status: :ok, location: @event }
      else
        format.html { render :edit, status: :unprocessable_entity }
        format.json { render json: @event.errors, status: :unprocessable_entity }
      end
    end
  end

  # DELETE /events/1 or /events/1.json
  def destroy
    @event.destroy!

    respond_to do |format|
      format.html { redirect_to events_path, status: :see_other, notice: "Event was successfully destroyed." }
      format.json { head :no_content }
    end
  end

  # --- 新しく追加するアクション ---
  def toggle_interest
    # セッションの初期化
    session[:interested_events] ||= []
    event_id = @event.id

    if session[:interested_events].include?(event_id)
      # 既にある場合は削除（解除）
      session[:interested_events].delete(event_id)
      flash.now[:notice] = "「興味あり」を解除しました"
    else
      # ない場合は追加
      session[:interested_events] << event_id
      flash.now[:notice] = "「興味あり」に登録しました"
    end

    # 元の画面に戻る
    redirect_back(fallback_location: events_path)
  end

  private
    # Use callbacks to share common setup or constraints between actions.
    def set_event
      @event = Event.find(params.expect(:id))
    end

    # Only allow a list of trusted parameters through.
    def event_params
      params.expect(event: [ :title, :body, :time, :online, :place])
    end
end