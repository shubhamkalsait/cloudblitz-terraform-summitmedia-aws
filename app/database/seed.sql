INSERT OR IGNORE INTO projects (name, client, status, deadline) VALUES
('Brand Refresh 2024', 'Nordic Foods AS', 'active', '2024-08-31'),
('Product Launch Video', 'Apex Gear Ltd', 'active', '2024-07-15'),
('Annual Report Design', 'HarborPoint Capital', 'completed', '2024-03-31'),
('Social Media Campaign', 'GreenLeaf Organics', 'on_hold', '2024-09-30');

INSERT OR IGNORE INTO assets (title, asset_type, file_path, description, project, file_size_mb, status) VALUES
('Hero Banner v3', 'image', 's3://summitmedia-assets/images/hero-banner-v3.png', 'Homepage hero for brand refresh', 'Brand Refresh 2024', 4.2, 'active'),
('Product Demo Cut 2', 'video', 's3://summitmedia-assets/videos/product-demo-cut2.mp4', 'Edited product demo, 90s version', 'Product Launch Video', 245.8, 'review'),
('Brand Voice-over Track', 'audio', 's3://summitmedia-assets/audio/brand-voiceover.mp3', 'Professional VO for campaign', 'Product Launch Video', 18.4, 'active'),
('Annual Report PDF Final', 'document', 's3://summitmedia-assets/docs/annual-report-2023-final.pdf', 'Board-approved annual report', 'Annual Report Design', 12.1, 'archived'),
('Logo Pack SVG', 'graphic', 's3://summitmedia-assets/graphics/logo-pack.zip', 'All logo variants in SVG format', 'Brand Refresh 2024', 2.3, 'active'),
('Instagram Story Set', 'image', 's3://summitmedia-assets/images/ig-stories-set.zip', '15 story templates', 'Social Media Campaign', 8.7, 'active'),
('Raw Footage Day 1', 'video', 's3://summitmedia-assets/videos/raw-footage-day1.mov', 'Unedited raw footage from shoot', 'Product Launch Video', 8420.0, 'archived'),
('Campaign Brief PDF', 'document', 's3://summitmedia-assets/docs/campaign-brief.pdf', 'Client-approved campaign brief', 'Social Media Campaign', 1.4, 'active');
