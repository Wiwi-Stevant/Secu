CREATE TABLE IF NOT EXISTS ctf_lab.credentials (
    id INT PRIMARY KEY AUTO_INCREMENT,
    service_name VARCHAR(80) NOT NULL,
    username VARCHAR(80) NOT NULL,
    secret_value VARCHAR(160) NOT NULL,
    notes VARCHAR(255) NOT NULL
);

INSERT INTO ctf_lab.credentials (service_name, username, secret_value, notes) VALUES
    ('demo-api', 'svc_catalog', 'CTF{fake_catalog_key_7f2a}', 'Fictional key; not valid outside this lab'),
    ('legacy-portal', 'analyst', 'training-only-2026', 'Synthetic training credential');
