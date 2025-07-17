class Api::V1::SqlGeneratorController < ApplicationController
  # require 'openai' # Optional: if you later use GPT

  def generate
    prompt = params[:prompt]

    return render json: { error: 'Prompt is required' }, status: :bad_request if prompt.blank?

    # For now: use simple hardcoded mappings (later replace with LLM or rules)
    sql = map_prompt_to_sql(prompt.downcase.strip)

    if sql
      render json: { sql: sql }, status: :ok
    else
      render json: { error: 'Could not generate SQL from the given prompt' }, status: :unprocessable_entity
    end
  end

  private

  def map_prompt_to_sql(prompt)
    case prompt
    when /(users.*last week|signed up)/i
      "SELECT * FROM users WHERE created_at >= CURRENT_DATE - INTERVAL '7 days';"
    when /orders.*last month/i
      "SELECT * FROM orders WHERE created_at >= date_trunc('month', CURRENT_DATE - INTERVAL '1 month');"
    when /total sales/i
      "SELECT SUM(amount) FROM orders;"
    when /all users/i
      "SELECT * FROM users;"
    else
      nil
    end
  end
end
