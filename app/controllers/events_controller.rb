# app/controllers/events_controller.rb

class EventsController < ApplicationController
  include EventsHelper
  helper_method :month_calendar_matrix

  before_action :authenticate_user!

  before_action :set_event,
                only: %i[
                  show
                  edit
                  update
                  destroy
                  toggle_interest
                ]

  before_action :authorize_event_management!,
                only: %i[
                  edit
                  update
                  destroy
                ]

  # GET /events
  # GET /events.json
  def index
    # week または month。指定がなければ週表示
    @view_mode =
      params[:view].presence_in(%w[week month]) || "week"

    base_date = parsed_start_date

    set_display_period(base_date)

    # 現在の表示期間に含まれるイベント
    events_scope = Event.where(
      time: @start_date.beginning_of_day..@end_date.end_of_day
    )

    # 対面・オンライン・興味ありの絞り込み
    events_scope = apply_filter(events_scope)

    # タイトル・本文・開催場所のキーワード検索
    events_scope = apply_keyword_search(events_scope)

    @events = events_scope.order(time: :asc).to_a

    # 現在時刻以降で、開催日時が最も近いイベント
    @next_event = Event
      .where.not(time: nil)
      .where("time >= ?", Time.current)
      .order(time: :asc)
      .first

    # 月表示で使用する日付別イベント
    if @view_mode == "month"
      @events_by_date = @events.group_by do |event|
        event.time.to_date
      end
    end
  end

  # GET /events/:id
  # GET /events/:id.json
  def show
  end

  # GET /events/new
  def new
    @event = current_user.events.build
  end

  # GET /events/:id/edit
  def edit
  end

  # POST /events
  # POST /events.json
  def create
    @event = current_user.events.build(event_params)

    # 管理者が作成した場合は公式イベント、
    # 一般ユーザーが作成した場合はユーザーイベント
    @event.event_type =
      current_user.admin? ? "admin_event" : "user_event"

    respond_to do |format|
      if @event.save
        format.html do
          redirect_to @event,
                      notice: "イベントを作成しました。"
        end

        format.json do
          render :show,
                 status: :created,
                 location: @event
        end
      else
        format.html do
          render :new,
                 status: :unprocessable_entity
        end

        format.json do
          render json: @event.errors,
                 status: :unprocessable_entity
        end
      end
    end
  end

  # PATCH/PUT /events/:id
  # PATCH/PUT /events/:id.json
  def update
    respond_to do |format|
      if @event.update(event_params)
        format.html do
          redirect_to @event,
                      notice: "イベントを更新しました。"
        end

        format.json do
          render :show,
                 status: :ok,
                 location: @event
        end
      else
        format.html do
          render :edit,
                 status: :unprocessable_entity
        end

        format.json do
          render json: @event.errors,
                 status: :unprocessable_entity
        end
      end
    end
  end

  # DELETE /events/:id
  # DELETE /events/:id.json
  def destroy
    @event.destroy!

    respond_to do |format|
      format.html do
        redirect_to events_path,
                    status: :see_other,
                    notice: "イベントを削除しました。"
      end

      format.json { head :no_content }
    end
  end

  # POST /events/:id/toggle_interest
  def toggle_interest
    session[:interested_events] ||= []

    if session[:interested_events].include?(@event.id)
      session[:interested_events].delete(@event.id)
      notice = "「興味あり」を解除しました。"
    else
      session[:interested_events] << @event.id
      notice = "「興味あり」に登録しました。"
    end

    redirect_back(
      fallback_location: events_path,
      notice: notice
    )
  end

  private

  # URLのIDに対応するイベントを取得
  def set_event
    @event = Event.find(params[:id])
  end

  # イベントの編集・更新・削除権限を確認
  def authorize_event_management!
    # 管理者はすべてのイベントを操作可能
    return if current_user.admin?

    # 一般ユーザーは公式イベントを操作できない
    if @event.admin_event?
      redirect_to @event,
                  alert: "公式イベントは管理者のみ編集・削除できます。"
      return
    end

    # 一般ユーザーは、自分が作成したユーザーイベントを操作可能
    return if @event.user_id == current_user.id

    # 他のユーザーが作成したイベントは操作不可
    redirect_to @event,
                alert: "他のユーザーが作成したイベントは編集・削除できません。"
  end

  # URLのstart_dateを安全にDateへ変換
  def parsed_start_date
    return Date.current if params[:start_date].blank?

    Date.iso8601(params[:start_date])
  rescue Date::Error, ArgumentError
    Date.current
  end

  # 週表示または月表示の期間を設定
  def set_display_period(base_date)
    if @view_mode == "month"
      @start_date = base_date.beginning_of_month
      @end_date = base_date.end_of_month
    else
      @start_date = base_date.beginning_of_week(:monday)
      @end_date = @start_date + 6.days
    end
  end

  # 対面・オンライン・興味ありフィルター
  def apply_filter(scope)
    case params[:filter]
    when "online"
      scope.where(online: true)
    when "in_person"
      scope.where(online: false)
    when "interested"
      scope.where(
        id: session[:interested_events] || []
      )
    else
      scope
    end
  end

  # イベント名・本文・開催場所のキーワード検索
  def apply_keyword_search(scope)
    keyword = params[:q].to_s.strip

    return scope if keyword.blank?

    escaped_keyword =
      ActiveRecord::Base.sanitize_sql_like(keyword)

    search_pattern = "%#{escaped_keyword}%"

    scope.where(
      <<~SQL.squish,
        title LIKE :keyword
        OR body LIKE :keyword
        OR place LIKE :keyword
      SQL
      keyword: search_pattern
    )
  end

  # フォームから受け付けるイベント情報
  #
  # user_id・event_type・adminは許可しない。
  # 所有者とイベント区分はサーバー側で自動設定する。
  def event_params
    params.require(:event).permit(
      :title,
      :body,
      :time,
      :online,
      :place
    )
  end

  # 月曜日始まりの月間カレンダーを生成
  def month_calendar_matrix(start_of_month)
    first_date = start_of_month.beginning_of_month
    last_date = start_of_month.end_of_month

    calendar_start =
      first_date.beginning_of_week(:monday)

    calendar_end =
      last_date.end_of_week(:monday)

    (calendar_start..calendar_end)
      .to_a
      .each_slice(7)
      .to_a
  end
end
