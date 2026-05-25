class PagesController < ApplicationController
  skip_before_action :authenticate_user!, only: %i[home leaderboard]

  def home
    public_scope = Deed.where(public: true)

    @total_deeds = public_scope.count
    villain_count = public_scope.where(villain_score: 51..100).count
    @villain_percentage = @total_deeds > 0 ? (villain_count * 100 / @total_deeds) : 0
    @saints_count = public_scope.where(villain_score: 0..50).count

    @deed_of_the_day = public_scope.where.not(villain_score: [-1, 0]).order(villain_score: :desc).first

    @deeds = public_scope.sort_by { |deed| deed.votes_for.where(vote_scope: nil).size }.last(3).reverse
  end

  def dashboard
    @deeds = current_user.deeds
  end

  def leaderboard
    # Rank users by villain votes (upvotes, no scope) on their public deeds
    ranked_users = User
      .joins(deeds: :votes_for)
      .where(deeds: { public: true })
      .where(votes: { vote_flag: true, vote_scope: nil, votable_type: "Deed" })
      .group("users.id")
      .order("villain_votes DESC")
      .limit(10)
      .select("users.*, COUNT(votes.id) AS villain_votes")

    user_ids = ranked_users.map(&:id)

    # Preload deeds + their votes in bulk to avoid N+1
    deeds_by_user = Deed
      .where(public: true, user_id: user_ids)
      .includes(:votes_for)
      .group_by(&:user_id)

    @leaderboard = ranked_users.map.with_index(1) do |user, rank|
      user_deeds = deeds_by_user[user.id] || []

      saint_total = user_deeds.sum do |deed|
        deed.votes_for.count { |v| v.vote_flag == false && v.vote_scope.nil? }
      end

      top_deed = user_deeds.max_by do |deed|
        deed.votes_for.count { |v| v.vote_flag == true && v.vote_scope.nil? }
      end

      {
        rank:          rank,
        user:          user,
        villain_votes: user.villain_votes.to_i,
        saint_votes:   saint_total,
        deed_count:    user_deeds.size,
        top_deed:      top_deed
      }
    end
  end
end
