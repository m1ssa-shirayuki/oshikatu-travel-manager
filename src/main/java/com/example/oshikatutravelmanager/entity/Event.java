package com.example.oshikatutravelmanager.entity;

import lombok.Data;

import java.time.LocalDate;
import java.time.OffsetDateTime;

@Data
public class Event {
    private Long eventId;
    // イベント名
    private String eventName;
    // 作品・アーティスト名
    private String artistName;
    // イベント種別
    private String eventType = "OTHER";
    // 開催場所
    private String venue;
    // 住所
    private String address;
    // 開催開始日
    private LocalDate startDate;
    // 開催終了日
    private LocalDate endDate;
    // 公式サイトURL
    private String officailOrl;
    // イベント説明
    private String description;
    // 画像パス
    private String imagePath;
    // 登録日時
    private OffsetDateTime createdAt;
    // 更新日時
    private OffsetDateTime updatedAt;
}
