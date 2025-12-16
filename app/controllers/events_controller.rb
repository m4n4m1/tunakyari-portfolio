class EventsController < ApplicationController
  before_action :set_event, only: %i[ show edit update destroy ]

  # GET /events or /events.json
  def index
    # 1. パラメータから日付を取得。なければ今日の日付を使用
    @start_date = params[:start_date] ? Date.parse(params[:start_date]) : Date.today
    
    # 2. その週の月曜日を基準にする場合（日曜始まりなら :sunday）
    # ここでは「基準日から1週間」を表示するため、そのままstart_dateを使います
    @end_date = @start_date + 6.days

    # 3. 期間でフィルタリング
    # timeカラムが日時(datetime)型であると仮定して、その日の00:00から最終日の23:59までを取得
    @events = Event.where(time: @start_date.beginning_of_day..@end_date.end_of_day)

    # 既存のフィルタリング（対面/オンライン）がある場合はここに組み合わせます
    if params[:filter] == 'online'
      @events = @events.where(online: true)
    elsif params[:filter] == 'in_person'
      @events = @events.where(online: false)
    end
    
    # 日付順に並び替え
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

  private
    # Use callbacks to share common setup or constraints between actions.
    def set_event
      @event = Event.find(params.expect(:id))
    end

    # Only allow a list of trusted parameters through.
    def event_params
      params.expect(event: [ :title, :body, :time, :online ])
    end
end