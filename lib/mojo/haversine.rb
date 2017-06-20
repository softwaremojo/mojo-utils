# frozen_string_literal: true

require_relative 'float/to_rad'

module Haversine
  EARTH_RADIUS_KM = 6378.1370
  EARTH_RADIUS_MI = 3963.1906

  def self.distance(*args)
    distance_in_radians(*args) * EARTH_RADIUS_KM
  end

  def self.distance_in_miles(*args)
    distance_in_radians(*args) * EARTH_RADIUS_MI
  end

  def self.distance_in_radians(src_lat, src_long, dst_lat, dst_long)
    lat  = (src_lat  - dst_lat).to_rad
    long = (src_long - dst_long).to_rad

    a = Math.sin(lat / 2)**2 +
        Math.cos(src_lat.to_rad) *
        Math.cos(dst_lat.to_rad) *
        Math.sin(long / 2)**2

    2 * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a))
  end
end
