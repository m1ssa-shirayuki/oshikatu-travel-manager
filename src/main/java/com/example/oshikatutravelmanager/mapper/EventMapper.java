package com.example.oshikatutravelmanager.mapper;

import com.example.oshikatutravelmanager.entity.Event;
import org.apache.ibatis.annotations.*;

import java.util.List;

@Mapper
public interface EventMapper {
    // イベント一覧を取得
    @Select("SELECT * FROM events ORDER BY start_date DESC NULLS LAST , event_id DESC")
    List<Event> findAll();

    // イベントからIDを取得
    @Select("SELECT * FROM events WHERE event_id = #{eventId}")
    Event findById(Long eventId);

    // イベントを登録
    @Insert("INSERT INTO events (event_name, artist_name, event_type, venue, address, start_date, end_date, official_url, description, image_path) VALUES (#{eventName}, #{artistName}, #{eventType}, #{venue}, #{address},#{startDate}, #{endDate}, #{officialUrl}, #{description}, #{imagePath})")
    @Options(useGeneratedKeys = true, keyProperty = "eventId", keyColumn = "event_id")
    void insert(Event event);

    // イベントを更新
    @Update("UPDATE events SET event_name = #{eventName}, artist_name = #{artistName}, event_type = #{eventType}, venue = #{venue}, address = #{address}, start_date = #{startDate}, end_date = #{endDate}, official_url = #{officialUrl}, description = #{description}, image_path = #{imagePath}WHERE event_id = #{eventId}")
    void update(Event event);;

    // イベントを削除
    @Delete("DELETE FROM events WHERE event_id = #{eventId}")
    void delete(Long eventId);
}
