class Movie < ApplicationRecord
  def self.all_ratings
    %w[G PG PG-13 R]
  end
  
  def self.find_in_tmdb(title, release_year = nil, 
                        language = 'all', api_key = '2df49e9bf29cace858f930dc6e9abb36' )
  # require
    base_url = 'https://api.themoviedb.org/3/search/movie'
    
    params = {
      api_key: api_key,
      query: title,
      language: (language == 'en' ? 'en-US' : nil),
      primary_release_year: release_year.presence
    }.compact  # remove nils
  
    
    response = Faraday.get(base_url, params)


    json = JSON.parse(response.body) rescue{}
  
    return [] unless json['results']
  
    json['results'].map do |movie_data|
      {
        title: movie_data['title'],
        release_date: movie_data['release_date'],
        rating: 'R',
        description: movie_data['overview'],
        tmdb_id: movie_data['id']
      }
    end
  end
  

  def self.with_ratings(ratings, sort_by)
    if ratings.nil?
      all.order sort_by
    else
      where(rating: ratings.map(&:upcase)).order sort_by
    end
  end
end