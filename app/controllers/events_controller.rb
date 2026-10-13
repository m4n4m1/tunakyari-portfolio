# app/controllers/events_controller.rb
class EventsController < ApplicationController
  include EventsHelper
  helper_method :month_calendar_matrix
  before_action :set_event, only: %i[ show edit update destroy toggle_interest ]

  # GET /events or /events.json
  def index
    # view: 'week' or 'month'（デフォルト: week）
    @view_mode = params[:view].presence_in(%w[week month]) || 'week'

    # start_date の解釈（パース失敗時は今日）
    begin
      base = params[:start_date].present? ? Date.parse(params[:start_date]) : Date.current
    rescue ArgumentError
      base = Date.current
    end

    if @view_mode == 'month'
      # 月表示: base の属する月の 1 日〜月末
      @start_date = base.beginning_of_month
      @end_date   = base.end_of_month
    else
      # 週表示: base を週の開始日に揃える（ここでは月曜始まり）
      @start_date = base.beginning_of_week(:monday)
      @end_date   = @start_date + 6.days
    end

    # 基本のイベント取得（time カラムを想定）
    events_scope = Event.where(time: @start_date.beginning_of_day..@end_date.end_of_day)

    # --- フィルタリング処理 ---
    case params[:filter]
    when 'online'
      events_scope = events_scope.where(online: true)
    when 'in_person'
      events_scope = events_scope.where(online: false)
    when 'interested'
      interested_ids = session[:interested_events] || []
      events_scope = events_scope.where(id: interested_ids)
    end

    @events = events_scope.order(time: :asc).to_a

    # 月表示用に日付ごとにグルーピングしておく
    if @view_mode == 'month'
      @events_by_date = @events.group_by { |e| e.time.to_date }
    end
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

  # POST /events/:id/toggle_interest
  def toggle_interest
    session[:interested_events] ||= []
    event_id = @event.id

    if session[:interested_events].include?(event_id)
      session[:interested_events].delete(event_id)
      flash[:notice] = "「興味あり」を解除しました"
    else
      session[:interested_events] << event_id
      flash[:notice] = "「興味あり」に登録しました"
    end

    redirect_back(fallback_location: events_path)
  end

  private

    def set_event
      @event = Event.find(params[:id])
    end

    def event_params
      params.require(:event).permit(:title, :body, :time, :online, :place)
    end
  private

  def month_calendar_matrix(start_of_month)
    first = start_of_month.beginning_of_month
    last  = start_of_month.end_of_month
    start_date = first.beginning_of_week(:monday)
    end_date   = last.end_of_week(:monday)

    matrix = []
    current = start_date
    while current <= end_date
      week = (0..6).map { |i| current + i.days }
      matrix << week
      current += 7.days
    end
    matrix
  end
end
