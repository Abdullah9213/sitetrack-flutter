-- SiteTracker Database Schema for Supabase
-- Run this SQL in your Supabase SQL editor

-- Enable necessary extensions
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- Companies table
CREATE TABLE companies (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name VARCHAR(255) NOT NULL,
    description TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Sites table (main data from Excel)
CREATE TABLE sites (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    company_id UUID REFERENCES companies(id) ON DELETE CASCADE,
    site_id VARCHAR(100) NOT NULL,
    location VARCHAR(255),
    address TEXT,
    status VARCHAR(50),
    site_type VARCHAR(100),
    installation_date DATE,
    last_maintenance DATE,
    coverage_radius VARCHAR(50),
    signal_strength VARCHAR(50),
    latitude DECIMAL(10, 8),
    longitude DECIMAL(11, 8),
    formatted_address TEXT,
    google_place_id VARCHAR(255),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    UNIQUE(company_id, site_id)
);

-- Users table (extends Supabase auth.users)
CREATE TABLE users (
    id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
    email VARCHAR(255) UNIQUE NOT NULL,
    name VARCHAR(255) NOT NULL,
    role VARCHAR(50) DEFAULT 'user' CHECK (role IN ('user', 'company_admin', 'super_admin')),
    company_id UUID REFERENCES companies(id),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- File uploads tracking
CREATE TABLE file_uploads (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    company_id UUID REFERENCES companies(id) ON DELETE CASCADE,
    filename VARCHAR(255) NOT NULL,
    file_url TEXT,
    records_count INTEGER DEFAULT 0,
    uploaded_by UUID REFERENCES users(id),
    uploaded_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Search history table
CREATE TABLE search_history (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    search_query TEXT NOT NULL,
    search_type VARCHAR(50) DEFAULT 'site',
    result_count INTEGER DEFAULT 0,
    searched_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Saved sites table
CREATE TABLE saved_sites (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    site_id UUID REFERENCES sites(id) ON DELETE CASCADE,
    saved_to_google_maps BOOLEAN DEFAULT FALSE,
    google_maps_url TEXT,
    saved_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    UNIQUE(user_id, site_id)
);

-- Create indexes for better performance
CREATE INDEX idx_sites_company_id ON sites(company_id);
CREATE INDEX idx_sites_site_id ON sites(site_id);
CREATE INDEX idx_sites_location ON sites(location);
CREATE INDEX idx_sites_status ON sites(status);
CREATE INDEX idx_users_email ON users(email);
CREATE INDEX idx_users_company_id ON users(company_id);
CREATE INDEX idx_search_history_user_id ON search_history(user_id);
CREATE INDEX idx_saved_sites_user_id ON saved_sites(user_id);

-- Full text search index for sites
CREATE INDEX idx_sites_search ON sites USING GIN (
    to_tsvector('english', COALESCE(site_id, '') || ' ' || COALESCE(location, '') || ' ' || COALESCE(address, ''))
);

-- Row Level Security (RLS) Policies
ALTER TABLE companies ENABLE ROW LEVEL SECURITY;
ALTER TABLE sites ENABLE ROW LEVEL SECURITY;
ALTER TABLE users ENABLE ROW LEVEL SECURITY;
ALTER TABLE file_uploads ENABLE ROW LEVEL SECURITY;
ALTER TABLE search_history ENABLE ROW LEVEL SECURITY;
ALTER TABLE saved_sites ENABLE ROW LEVEL SECURITY;

-- Companies policies
CREATE POLICY "Users can view companies they belong to" ON companies
    FOR SELECT USING (
        auth.uid() IN (
            SELECT id FROM users WHERE company_id = companies.id
        ) OR
        auth.uid() IN (
            SELECT id FROM users WHERE role = 'super_admin'
        )
    );

CREATE POLICY "Admins can insert companies" ON companies
    FOR INSERT WITH CHECK (
        auth.uid() IN (
            SELECT id FROM users WHERE role IN ('company_admin', 'super_admin')
        )
    );

-- Sites policies
CREATE POLICY "Users can view sites from their company" ON sites
    FOR SELECT USING (
        company_id IN (
            SELECT company_id FROM users WHERE id = auth.uid()
        ) OR
        auth.uid() IN (
            SELECT id FROM users WHERE role = 'super_admin'
        )
    );

CREATE POLICY "Admins can insert sites" ON sites
    FOR INSERT WITH CHECK (
        auth.uid() IN (
            SELECT id FROM users WHERE role IN ('company_admin', 'super_admin')
        )
    );

-- Users policies
CREATE POLICY "Users can view their own profile" ON users
    FOR SELECT USING (auth.uid() = id);

CREATE POLICY "Users can update their own profile" ON users
    FOR UPDATE USING (auth.uid() = id);

-- Search history policies
CREATE POLICY "Users can view their own search history" ON search_history
    FOR ALL USING (auth.uid() = user_id);

-- Saved sites policies
CREATE POLICY "Users can manage their own saved sites" ON saved_sites
    FOR ALL USING (auth.uid() = user_id);

-- Functions for updated_at timestamps
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ language 'plpgsql';

-- Triggers for updated_at
CREATE TRIGGER update_companies_updated_at BEFORE UPDATE ON companies
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_sites_updated_at BEFORE UPDATE ON sites
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_users_updated_at BEFORE UPDATE ON users
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- Sample data (optional)
INSERT INTO companies (name, description) VALUES 
    ('SSL Corp', 'SSL Corporation data for cell sites'),
    ('Ufone', 'Ufone telecom data for sites');

-- Note: You'll need to create your first user manually after authentication
-- or through the Supabase dashboard
